import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import '../../llm/categorization_agent.dart';

/// CRUD for per-category visibility configuration (`Categories` table).
///
/// `InboxSyncService` reads these (via [getVisibility]) to decide whether a
/// newly-categorized message should fire a priority-notify push
/// notification, and `InboxScreen` reads them to filter out hidden messages.
class CategoriesRepository {
  /// The default visibility for any category without a `Categories` row.
  static const defaultVisibility = 'visible';

  /// Every category name known to the app: the fixed built-in categories,
  /// plus any distinct `category` value ever stored on a `Messages` row or
  /// learned via `PromptAdjustments`. Fixed categories come first (in their
  /// declared order), followed by any other known categories sorted
  /// alphabetically.
  Future<List<String>> getAllKnownCategoryNames(AppDatabase db) async {
    final messageCategories = await (db.selectOnly(db.messages, distinct: true)
          ..addColumns([db.messages.category])
          ..where(db.messages.category.isNotNull()))
        .map((row) => row.read(db.messages.category))
        .get();

    final adjustmentCategories = await (db.selectOnly(db.promptAdjustments, distinct: true)
          ..addColumns([db.promptAdjustments.category]))
        .map((row) => row.read(db.promptAdjustments.category))
        .get();

    final seen = <String>{...fixedCategories};
    final extras = <String>{
      ...messageCategories.whereType<String>(),
      ...adjustmentCategories.whereType<String>(),
    }..removeWhere(seen.contains);

    final sortedExtras = extras.toList()..sort();

    return [...fixedCategories, ...sortedExtras];
  }

  /// Returns the configured visibility for [categoryName], or
  /// [defaultVisibility] if it has no `Categories` row yet.
  Future<String> getVisibility(AppDatabase db, String categoryName) async {
    final row = await (db.select(db.categories)
          ..where((tbl) => tbl.name.equals(categoryName)))
        .getSingleOrNull();
    return row?.visibility ?? defaultVisibility;
  }

  /// Upserts the `Categories` row for [categoryName] with [visibility].
  Future<void> setVisibility(
    AppDatabase db,
    String categoryName,
    String visibility,
  ) async {
    final existing = await (db.select(db.categories)
          ..where((tbl) => tbl.name.equals(categoryName)))
        .getSingleOrNull();

    if (existing == null) {
      await db.into(db.categories).insert(
            CategoriesCompanion.insert(
              name: categoryName,
              visibility: Value(visibility),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    } else {
      await (db.update(db.categories)..where((tbl) => tbl.id.equals(existing.id)))
          .write(CategoriesCompanion(visibility: Value(visibility)));
    }
  }

  /// Loads a `categoryName -> visibility` map for every row currently in
  /// the `Categories` table. Convenience for callers that need to filter a
  /// batch of messages (e.g. `InboxScreen`) without one query per category.
  Future<Map<String, String>> getAllVisibilities(AppDatabase db) async {
    final rows = await db.select(db.categories).get();
    return {for (final row in rows) row.name: row.visibility};
  }
}
