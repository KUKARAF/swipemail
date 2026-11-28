import 'dart:convert';

import 'package:drift/drift.dart';

import '../core/db/app_database.dart';
import 'litellm_client.dart';
import 'model_registry.dart';

/// Fixed, built-in triage categories. Active `Topics` can also act as a
/// category value (short-circuited before any LLM call), so this list is
/// not exhaustive of every possible `category` string stored on a message.
const List<String> fixedCategories = [
  'spam',
  'sales_pitch',
  'friends',
  'event',
  'billing_info',
  'account_info',
  'taxes',
];

/// Result of a categorization decision, regardless of whether it was
/// short-circuited (favorite contact / active topic match) or decided by
/// the LLM.
class CategorizationResult {
  final String category;
  final double confidence;
  final bool usedLlm;
  final String? modelUsed;

  const CategorizationResult({
    required this.category,
    required this.confidence,
    required this.usedLlm,
    this.modelUsed,
  });

  @override
  String toString() =>
      'CategorizationResult(category: $category, confidence: $confidence, '
      'usedLlm: $usedLlm, modelUsed: $modelUsed)';
}

/// Decides the category for an email using, in order:
/// 1. A matching `FavoriteContacts` row for [fromAddress] (bias category).
/// 2. A matching active `Topics` row (keyword match against
///    `triggerDescription`).
/// 3. An LLM call via [LiteLlmClient], informed by learned
///    `PromptAdjustments` corrections.
class CategorizationAgent {
  final AppDatabase db;
  final LiteLlmClient _liteLlmClient;

  CategorizationAgent(this.db, {LiteLlmClient? liteLlmClient})
      : _liteLlmClient = liteLlmClient ?? LiteLlmClient();

  /// Runs the full categorization decision for a message described by its
  /// raw fields (no full Drift row required, so this is easy to call from
  /// anywhere, e.g. right after an IMAP fetch, before a row even exists).
  Future<CategorizationResult> categorize({
    required String fromAddress,
    String? fromName,
    required String subject,
    String? snippet,
  }) async {
    final favoriteMatch = await _matchFavoriteContact(fromAddress);
    if (favoriteMatch != null) {
      return CategorizationResult(
        category: favoriteMatch,
        confidence: 1.0,
        usedLlm: false,
      );
    }

    final topicMatch = await _matchActiveTopic(subject, snippet);
    if (topicMatch != null) {
      return CategorizationResult(
        category: topicMatch,
        confidence: 1.0,
        usedLlm: false,
      );
    }

    return _categorizeWithLlm(
      fromAddress: fromAddress,
      fromName: fromName,
      subject: subject,
      snippet: snippet,
    );
  }

  /// Loads the `Messages` row with [messageId], runs [categorize] against
  /// its fields, and persists the decision (`category`, `categoryConfidence`,
  /// `llmModelUsed`) back onto that row.
  Future<void> categorizeAndStore(int messageId) async {
    final message = await (db.select(db.messages)
          ..where((tbl) => tbl.id.equals(messageId)))
        .getSingleOrNull();
    if (message == null) {
      throw StateError('No message with id $messageId');
    }

    final result = await categorize(
      fromAddress: message.fromAddress,
      fromName: message.fromName,
      subject: message.subject,
      snippet: message.snippet,
    );

    await (db.update(db.messages)..where((tbl) => tbl.id.equals(messageId)))
        .write(
      MessagesCompanion(
        category: Value(result.category),
        categoryConfidence: Value(result.confidence),
        llmModelUsed: Value(result.modelUsed),
      ),
    );
  }

  Future<String?> _matchFavoriteContact(String fromAddress) async {
    final contact = await (db.select(db.favoriteContacts)
          ..where((tbl) => tbl.emailAddress.equals(fromAddress)))
        .getSingleOrNull();
    return contact?.biasCategory;
  }

  Future<String?> _matchActiveTopic(String subject, String? snippet) async {
    final topics = await (db.select(db.topics)
          ..where((tbl) => tbl.active.equals(true) & tbl.archivedAt.isNull()))
        .get();
    if (topics.isEmpty) return null;

    final haystack = '$subject ${snippet ?? ''}'.toLowerCase();

    for (final topic in topics) {
      final words = _significantWords(topic.triggerDescription);
      if (words.isEmpty) continue;
      final matches = words.any((word) => haystack.contains(word));
      if (matches) {
        return topic.name;
      }
    }
    return null;
  }

  /// Splits a trigger description into lowercase words of 4+ characters,
  /// dropping common stopwords. Intentionally simple keyword containment,
  /// not a full text matcher.
  List<String> _significantWords(String triggerDescription) {
    const stopwords = {
      'this', 'that', 'with', 'from', 'about', 'when', 'where', 'which',
      'anything', 'something', 'emails', 'email', 'message', 'messages',
      'related', 'regarding',
    };
    return triggerDescription
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((w) => w.length >= 4 && !stopwords.contains(w))
        .toSet()
        .toList();
  }

  Future<CategorizationResult> _categorizeWithLlm({
    required String fromAddress,
    String? fromName,
    required String subject,
    String? snippet,
  }) async {
    final modelRegistry = ModelRegistryRepository(db);
    final defaultModel = await modelRegistry.getDefaultModel();
    if (defaultModel == null) {
      throw StateError('No default LLM model configured in LlmModels table');
    }

    final adjustments = await (db.select(db.promptAdjustments)
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.id)]))
        .get();

    if (defaultModel.isDecisionApi) {
      return _categorizeWithDecisionApi(
        defaultModel: defaultModel,
        fromAddress: fromAddress,
        fromName: fromName,
        subject: subject,
        snippet: snippet,
        adjustments: adjustments,
      );
    }

    final prompt = _buildPrompt(
      fromAddress: fromAddress,
      fromName: fromName,
      subject: subject,
      snippet: snippet,
      adjustments: adjustments,
    );

    final rawResponse = await _liteLlmClient.chatCompletion(
      model: defaultModel.modelId,
      messages: [
        {'role': 'user', 'content': prompt},
      ],
    );

    final parsed = _parseLlmResponse(rawResponse);

    return CategorizationResult(
      category: parsed.category,
      confidence: parsed.confidence,
      usedLlm: true,
      modelUsed: defaultModel.modelId,
    );
  }

  /// Short descriptions for the fixed categories, used as `criteria` entries
  /// for the Decisions API's `choice` question type.
  static const Map<String, String> _fixedCategoryCriteria = {
    'spam': 'Unsolicited junk or scam email.',
    'sales_pitch': 'Marketing or promotional email trying to sell something.',
    'friends': 'Personal email from a known contact.',
    'event': 'Invitation or reminder about an event.',
    'billing_info': 'Invoice, payment, or purchase confirmation.',
    'account_info': 'Account security, login, or settings notification.',
    'taxes': 'Tax authority or tax filing related.',
  };

  Future<CategorizationResult> _categorizeWithDecisionApi({
    required LlmModel defaultModel,
    required String fromAddress,
    String? fromName,
    required String subject,
    String? snippet,
    required List<PromptAdjustment> adjustments,
  }) async {
    final criteria = <String, String>{..._fixedCategoryCriteria};
    final options = <String>[...fixedCategories];

    // Most recent adjustment per learned category (adjustments are ordered
    // by ascending id, so the last occurrence wins).
    final latestCorrectionByCategory = <String, PromptAdjustment>{};
    for (final adjustment in adjustments) {
      latestCorrectionByCategory[adjustment.userCorrection] = adjustment;
    }

    for (final entry in latestCorrectionByCategory.entries) {
      if (fixedCategories.contains(entry.key)) continue;
      options.add(entry.key);
      criteria[entry.key] = entry.value.userCorrection;
    }

    final state = <String, dynamic>{
      'subject': subject,
      'from': fromAddress,
      'fromName': fromName ?? '',
      'snippet': snippet ?? '',
    };

    const instructions =
        'Classify this email into the single best category based on its '
        'subject, sender, and snippet.';

    final response = await _liteLlmClient.decisionRequest(
      model: defaultModel.modelId,
      state: state,
      questions: {
        'category': {
          'type': 'choice',
          'options': options,
          'criteria': criteria,
          'instructions': instructions,
        },
      },
    );

    final answers = response['answers'] as Map<String, dynamic>?;
    final categoryAnswer = answers?['category'] as Map<String, dynamic>?;
    final category = categoryAnswer?['choice'];
    final confidence = categoryAnswer?['confidence'];

    if (category is! String) {
      throw LiteLlmException(
        'Decisions API response missing string choice: $response',
      );
    }

    final confidenceValue = confidence is num ? confidence.toDouble() : 0.5;

    return CategorizationResult(
      category: category,
      confidence: confidenceValue,
      usedLlm: true,
      modelUsed: defaultModel.modelId,
    );
  }

  String _buildPrompt({
    required String fromAddress,
    String? fromName,
    required String subject,
    String? snippet,
    required List<PromptAdjustment> adjustments,
  }) {
    final buffer = StringBuffer();
    buffer.writeln(
      'You are an email triage classifier. Classify the email below into '
      'exactly one of these fixed categories: ${fixedCategories.join(', ')}.',
    );

    if (adjustments.isNotEmpty) {
      buffer.writeln();
      buffer.writeln(
        'Consider these learned corrections from the user\'s past feedback '
        '(few-shot examples of emails and the category they should be '
        'classified as):',
      );
      for (final adjustment in adjustments) {
        final exampleSubject = adjustment.exampleSubject ?? '(no subject)';
        final exampleSnippet = adjustment.exampleSnippet ?? '';
        buffer.writeln(
          '- An email like subject "$exampleSubject" snippet "$exampleSnippet" '
          'should be category "${adjustment.userCorrection}".',
        );
      }
    }

    buffer.writeln();
    buffer.writeln('Email to classify:');
    buffer.writeln('From: ${fromName ?? ''} <$fromAddress>');
    buffer.writeln('Subject: $subject');
    buffer.writeln('Snippet: ${snippet ?? ''}');

    buffer.writeln();
    buffer.writeln(
      'Respond with strict JSON only, no prose, no markdown code fences, '
      'in exactly this shape: {"category": "<one of the fixed categories>", '
      '"confidence": <number between 0.0 and 1.0>}',
    );

    return buffer.toString();
  }

  _ParsedLlmResult _parseLlmResponse(String rawResponse) {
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
        'Could not parse categorization JSON from LLM response: $rawResponse',
      );
    }

    final category = json['category'];
    final confidence = json['confidence'];
    if (category is! String) {
      throw LiteLlmException(
        'Categorization JSON missing string "category": $rawResponse',
      );
    }

    double confidenceValue;
    if (confidence is num) {
      confidenceValue = confidence.toDouble();
    } else {
      confidenceValue = 0.5;
    }

    return _ParsedLlmResult(category: category, confidence: confidenceValue);
  }
}

/// Convenience top-level function matching the simple call signature: loads
/// the message, categorizes it, and persists the result. Equivalent to
/// `CategorizationAgent(db).categorizeAndStore(messageId)`.
Future<void> categorizeAndStore(AppDatabase db, int messageId) {
  return CategorizationAgent(db).categorizeAndStore(messageId);
}

class _ParsedLlmResult {
  final String category;
  final double confidence;

  const _ParsedLlmResult({required this.category, required this.confidence});
}
