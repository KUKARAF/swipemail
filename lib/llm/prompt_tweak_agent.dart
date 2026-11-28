import 'dart:convert';

import 'package:drift/drift.dart';

import '../core/db/app_database.dart';
import 'categorization_agent.dart';
import 'litellm_client.dart';
import 'model_registry.dart';

/// Swipe-left "what should this be instead?" correction flow.
///
/// Unlike the old deterministic version of this agent, this reasons about
/// the user's free-text correction using its own independently-selectable
/// model (`ModelRegistryRepository.getOversightDefaultModel`, separate from
/// the decision model used by `CategorizationAgent`). It decides:
///   (a) the correct category for the message — one of `fixedCategories` or
///       a net-new category name if the user's text clearly implies one.
///   (b) a concise, reusable few-shot rule to store as a `PromptAdjustments`
///       row, so `CategorizationAgent`'s future prompts learn a
///       generalizable rule rather than the user's raw, one-off phrasing.
///
/// If the oversight model call or its response parsing fails, this falls
/// back to the old deterministic behavior (store the user's raw text
/// verbatim) so the correction is never silently dropped.
class PromptTweakAgent {
  final AppDatabase db;
  final LiteLlmClient _liteLlmClient;

  PromptTweakAgent(this.db, {LiteLlmClient? liteLlmClient})
      : _liteLlmClient = liteLlmClient ?? LiteLlmClient();

  /// Loads the `Messages` row with [messageId], asks the oversight model to
  /// reason about [userText] (the user's raw answer to "what should this
  /// email be instead?") in light of the message's current (wrong)
  /// `category` and any previously learned `PromptAdjustments`, records the
  /// model's reasoned rule as a new `PromptAdjustments` row, and updates the
  /// message's own `category` to the model's decision with
  /// `categoryConfidence` 1.0 and `llmModelUsed` set to the oversight
  /// model's id (this is now a reasoned, model-made decision, not an
  /// unmodeled guess).
  ///
  /// Falls back to the old deterministic behavior (store [userText] verbatim
  /// as both `category` and `userCorrection`, `llmModelUsed: null`) if the
  /// oversight model call or response parsing fails for any reason.
  ///
  /// Returns the inserted `PromptAdjustments` row id and the message's
  /// category fields from before the correction, so callers (the triage
  /// deck's undo) can reverse both writes.
  Future<CorrectionResult> applyCorrectionAndRecategorize({
    required int messageId,
    required String userText,
  }) async {
    final message = await (db.select(db.messages)
          ..where((tbl) => tbl.id.equals(messageId)))
        .getSingleOrNull();
    if (message == null) {
      throw StateError('No message with id $messageId');
    }

    final adjustments = await db.select(db.promptAdjustments).get();

    String resolvedCategory;
    String learnedRule;
    String? modelUsed;

    try {
      final modelRegistry = ModelRegistryRepository(db);
      final oversightModel = await modelRegistry.getOversightDefaultModel();
      if (oversightModel == null) {
        throw StateError('No oversight default LLM model configured in LlmModels table');
      }

      final prompt = _buildPrompt(
        message: message,
        userText: userText,
        adjustments: adjustments,
      );

      final rawResponse = await _liteLlmClient.chatCompletion(
        model: oversightModel.modelId,
        messages: [
          {'role': 'user', 'content': prompt},
        ],
      );

      final parsed = _parseOversightResponse(rawResponse);
      resolvedCategory = parsed.category;
      learnedRule = parsed.learnedRule;
      modelUsed = oversightModel.modelId;
    } catch (_) {
      // Fallback: the oversight model is unreachable, unconfigured, or
      // returned something we couldn't parse. Don't drop the user's
      // correction — fall back to the old deterministic behavior of
      // storing their raw text verbatim, with no model credited.
      resolvedCategory = userText;
      learnedRule = "User said this should be '$userText'";
      modelUsed = null;
    }

    final adjustmentId = await db.into(db.promptAdjustments).insert(
          PromptAdjustmentsCompanion.insert(
            category: resolvedCategory,
            userCorrection: learnedRule,
            exampleSubject: Value(message.subject),
            exampleSnippet: Value(message.snippet),
          ),
        );

    await (db.update(db.messages)..where((tbl) => tbl.id.equals(messageId)))
        .write(
      MessagesCompanion(
        category: Value(resolvedCategory),
        categoryConfidence: const Value(1.0),
        llmModelUsed: Value(modelUsed),
      ),
    );

    return CorrectionResult(
      adjustmentId: adjustmentId,
      previousCategory: message.category,
      previousConfidence: message.categoryConfidence,
      previousModelUsed: message.llmModelUsed,
    );
  }

  String _buildPrompt({
    required Message message,
    required String userText,
    required List<PromptAdjustment> adjustments,
  }) {
    final buffer = StringBuffer();
    buffer.writeln(
      'You are an email triage oversight agent. The user swiped left on an '
      'email because its assigned category was wrong, and typed free text '
      'describing what it should be instead. Decide the correct category '
      'for this email and a concise, reusable rule to remember for future '
      'similar emails.',
    );

    buffer.writeln();
    buffer.writeln(
      'The fixed built-in categories are: ${fixedCategories.join(', ')}. '
      'If the user\'s text clearly implies a category outside this fixed '
      'list, you may choose a new, short, snake_case category name instead '
      'of forcing it into one of the fixed ones.',
    );

    if (adjustments.isNotEmpty) {
      buffer.writeln();
      buffer.writeln(
        'Previously learned corrections (do not contradict these unless '
        'this new correction clearly overrides them):',
      );
      for (final adjustment in adjustments) {
        final exampleSubject = adjustment.exampleSubject ?? '(no subject)';
        buffer.writeln(
          '- Subject "$exampleSubject": ${adjustment.userCorrection} '
          '(category: "${adjustment.category}")',
        );
      }
    }

    buffer.writeln();
    buffer.writeln('Email being corrected:');
    buffer.writeln('From: ${message.fromName ?? ''} <${message.fromAddress}>');
    buffer.writeln('Subject: ${message.subject}');
    buffer.writeln('Snippet: ${message.snippet ?? ''}');
    buffer.writeln('Current (wrong) category: ${message.category ?? '(none)'}');

    buffer.writeln();
    buffer.writeln('User\'s raw answer to "what should this email be instead?": "$userText"');

    buffer.writeln();
    buffer.writeln(
      'Respond with strict JSON only, no prose, no markdown code fences, in '
      'exactly this shape: {"category": "<fixed category or new snake_case '
      'name>", "learnedRule": "<a concise, generalizable rule describing '
      'when future emails like this should get this category, phrased as a '
      'rule, not a restatement of the user\'s raw text>"}',
    );

    return buffer.toString();
  }

  _OversightResult _parseOversightResponse(String rawResponse) {
    var text = rawResponse.trim();

    if (text.startsWith('```')) {
      text = text.replaceFirst(RegExp(r'^```[a-zA-Z]*\s*'), '');
      if (text.endsWith('```')) {
        text = text.substring(0, text.length - 3);
      }
      text = text.trim();
    }

    Map<String, dynamic> json;
    try {
      json = jsonDecode(text) as Map<String, dynamic>;
    } catch (e) {
      throw LiteLlmException(
        'Could not parse oversight JSON from LLM response: $rawResponse',
      );
    }

    final category = json['category'];
    final learnedRule = json['learnedRule'];
    if (category is! String || category.trim().isEmpty) {
      throw LiteLlmException(
        'Oversight JSON missing string "category": $rawResponse',
      );
    }
    if (learnedRule is! String || learnedRule.trim().isEmpty) {
      throw LiteLlmException(
        'Oversight JSON missing string "learnedRule": $rawResponse',
      );
    }

    return _OversightResult(category: category, learnedRule: learnedRule);
  }
}

class _OversightResult {
  final String category;
  final String learnedRule;

  const _OversightResult({required this.category, required this.learnedRule});
}

/// What [PromptTweakAgent.applyCorrectionAndRecategorize] wrote, plus the
/// message's prior category fields, so the write can be reversed.
class CorrectionResult {
  final int adjustmentId;
  final String? previousCategory;
  final double? previousConfidence;
  final String? previousModelUsed;

  const CorrectionResult({
    required this.adjustmentId,
    required this.previousCategory,
    required this.previousConfidence,
    required this.previousModelUsed,
  });
}
