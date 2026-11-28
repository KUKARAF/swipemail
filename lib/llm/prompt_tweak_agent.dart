import 'package:drift/drift.dart';

import '../core/db/app_database.dart';

/// Swipe-left "what should this be instead?" correction flow.
///
/// Records a user correction as a `PromptAdjustments` row (the exact shape
/// `CategorizationAgent` reads back out as few-shot examples when building
/// its LLM prompt — see `categorization_agent.dart`'s `_buildPrompt`), and
/// applies the correction directly to the message the user swiped on
/// without re-running the LLM (the user has already told us the answer, so
/// there is nothing left for the model to guess).
class PromptTweakAgent {
  final AppDatabase db;

  PromptTweakAgent(this.db);

  /// Inserts a learned correction into `PromptAdjustments`. [correctedCategory]
  /// becomes both the `category` and (worded as a sentence) the
  /// `userCorrection` fields that `CategorizationAgent` surfaces as a
  /// few-shot example on future categorization calls.
  Future<void> recordCorrection({
    required String correctedCategory,
    required String exampleSubject,
    String? exampleSnippet,
  }) async {
    await db.into(db.promptAdjustments).insert(
          PromptAdjustmentsCompanion.insert(
            category: correctedCategory,
            userCorrection:
                "User said this should be '$correctedCategory'",
            exampleSubject: Value(exampleSubject),
            exampleSnippet: Value(exampleSnippet),
          ),
        );
  }

  /// Loads the `Messages` row with [messageId], records the correction as a
  /// learned `PromptAdjustments` example, then sets that same message's own
  /// `category` to [correctedCategory] with `categoryConfidence` 1.0 and
  /// `llmModelUsed` cleared to null — this is now user-confirmed ground
  /// truth, not an LLM guess, so the LLM is not re-run on this message.
  Future<void> applyCorrectionAndRecategorize({
    required AppDatabase db,
    required int messageId,
    required String correctedCategory,
  }) async {
    final message = await (db.select(db.messages)
          ..where((tbl) => tbl.id.equals(messageId)))
        .getSingleOrNull();
    if (message == null) {
      throw StateError('No message with id $messageId');
    }

    await recordCorrection(
      correctedCategory: correctedCategory,
      exampleSubject: message.subject,
      exampleSnippet: message.snippet,
    );

    await (db.update(db.messages)..where((tbl) => tbl.id.equals(messageId)))
        .write(
      MessagesCompanion(
        category: Value(correctedCategory),
        categoryConfidence: const Value(1.0),
        llmModelUsed: const Value(null),
      ),
    );
  }
}
