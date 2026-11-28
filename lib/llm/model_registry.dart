import 'package:drift/drift.dart';

import '../core/db/app_database.dart';

/// Static description of a featured model, used to seed the `llm_models`
/// table on first run.
class LlmModelInfo {
  final String modelId;
  final String displayName;
  final bool isFeatured;
  final bool isDefault;
  final bool isOversightDefault;
  final bool isDecisionApi;

  const LlmModelInfo({
    required this.modelId,
    required this.displayName,
    this.isFeatured = false,
    this.isDefault = false,
    this.isOversightDefault = false,
    this.isDecisionApi = false,
  });
}

/// The models surfaced by default in model selection UI. Decision-model
/// default is `mammoth-1`, a calibrated classifier reached via the Decisions
/// API (`POST /v1/systemone`, see [LiteLlmClient.decisionRequest]) rather
/// than chat completions — fast (`output_tokens: 0`) and cheap, hence
/// [LlmModelInfo.isDecisionApi]. Oversight-agent default is
/// `openrouter/~anthropic/claude-haiku-latest` (fast, no hidden reasoning) —
/// the two settings are independent from first seed onward. `qwen3.6-27b`
/// and `alibaba/qwen4-max` are featured non-default alternates a user can
/// switch the decision model to (e.g. if `mammoth-1` is ever slow or
/// unavailable); `qwen3.6-27b` emits lengthy hidden chain-of-thought on every
/// call (tens of seconds per categorization).
const List<LlmModelInfo> featuredModels = [
  LlmModelInfo(
    modelId: 'mammoth-1',
    displayName: 'Mammoth 1',
    isFeatured: true,
    isDefault: true,
    isDecisionApi: true,
  ),
  LlmModelInfo(
    modelId: 'alibaba/qwen4-max',
    displayName: 'Qwen 4 Max',
    isFeatured: true,
  ),
  LlmModelInfo(
    modelId: 'openrouter/~anthropic/claude-haiku-latest',
    displayName: 'Claude Haiku (latest)',
    isFeatured: true,
    isOversightDefault: true,
  ),
  LlmModelInfo(
    modelId: 'qwen3.6-27b',
    displayName: 'Qwen 3.6 27B',
    isFeatured: true,
  ),
];

/// Repository backed by the Drift `LlmModels` table: seeds the featured
/// models, tracks which model is the current default, and allows adding
/// arbitrary custom model ids.
class ModelRegistryRepository {
  final AppDatabase _db;

  ModelRegistryRepository(this._db);

  /// Inserts the featured models if they are not already present. Safe to
  /// call on every app start.
  Future<void> seedFeaturedModels() async {
    for (final model in featuredModels) {
      final existing = await (_db.select(_db.llmModels)
            ..where((tbl) => tbl.modelId.equals(model.modelId)))
          .getSingleOrNull();
      if (existing != null) continue;

      await _db.into(_db.llmModels).insert(
            LlmModelsCompanion.insert(
              modelId: model.modelId,
              displayName: model.displayName,
              isFeatured: Value(model.isFeatured),
              isDefault: Value(model.isDefault),
              isOversightDefault: Value(model.isOversightDefault),
              isDecisionApi: Value(model.isDecisionApi),
            ),
          );
    }
  }

  /// Returns all registered models (featured and custom).
  Future<List<LlmModel>> getAllModels() {
    return _db.select(_db.llmModels).get();
  }

  /// Returns the model currently marked as default, if any.
  Future<LlmModel?> getDefaultModel() {
    return (_db.select(_db.llmModels)..where((tbl) => tbl.isDefault.equals(true)))
        .getSingleOrNull();
  }

  /// Marks [modelId] as the default model, clearing the flag on all others.
  /// Throws a [StateError] if [modelId] is not a registered model.
  Future<void> setDefaultModel(String modelId) async {
    final target = await (_db.select(_db.llmModels)
          ..where((tbl) => tbl.modelId.equals(modelId)))
        .getSingleOrNull();
    if (target == null) {
      throw StateError('Model $modelId is not registered');
    }

    await _db.transaction(() async {
      await _db.update(_db.llmModels).write(const LlmModelsCompanion(isDefault: Value(false)));
      await (_db.update(_db.llmModels)..where((tbl) => tbl.modelId.equals(modelId)))
          .write(const LlmModelsCompanion(isDefault: Value(true)));
    });
  }

  /// Returns the model currently marked as the oversight-agent default, if
  /// any. Used by `PromptTweakAgent` for its reasoning calls, independent
  /// from [getDefaultModel] (the decision-model default).
  Future<LlmModel?> getOversightDefaultModel() {
    return (_db.select(_db.llmModels)
          ..where((tbl) => tbl.isOversightDefault.equals(true)))
        .getSingleOrNull();
  }

  /// Marks [modelId] as the oversight-agent default, clearing the flag on
  /// all others. Throws a [StateError] if [modelId] is not a registered
  /// model.
  Future<void> setOversightDefaultModel(String modelId) async {
    final target = await (_db.select(_db.llmModels)
          ..where((tbl) => tbl.modelId.equals(modelId)))
        .getSingleOrNull();
    if (target == null) {
      throw StateError('Model $modelId is not registered');
    }

    await _db.transaction(() async {
      await _db
          .update(_db.llmModels)
          .write(const LlmModelsCompanion(isOversightDefault: Value(false)));
      await (_db.update(_db.llmModels)..where((tbl) => tbl.modelId.equals(modelId)))
          .write(const LlmModelsCompanion(isOversightDefault: Value(true)));
    });
  }

  /// Adds a fully custom model by an arbitrary string id (e.g. a raw
  /// LiteLLM model name the user types in). Not marked featured or default.
  Future<void> addCustomModel({required String modelId, required String displayName}) async {
    await _db.into(_db.llmModels).insert(
          LlmModelsCompanion.insert(
            modelId: modelId,
            displayName: displayName,
            isFeatured: const Value(false),
            isDefault: const Value(false),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }
}
