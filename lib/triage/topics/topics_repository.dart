import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';

/// CRUD for user-created "important topics" (`Topics` table).
///
/// `CategorizationAgent` reads active topics (`active == true &&
/// archivedAt == null`) to short-circuit-match incoming messages against
/// `triggerDescription` keywords — see `categorization_agent.dart`'s
/// `_matchActiveTopic`. Writes here must keep that shape intact.
class TopicsRepository {
  /// Inserts a new active `Topics` row.
  Future<int> createTopic(
    AppDatabase db, {
    required String name,
    required String triggerDescription,
  }) {
    return db.into(db.topics).insert(
          TopicsCompanion.insert(
            name: name,
            triggerDescription: triggerDescription,
          ),
        );
  }

  /// All topics currently eligible for `CategorizationAgent` short-circuit
  /// matching: `active == true` and not archived.
  Future<List<Topic>> getActiveTopics(AppDatabase db) {
    return (db.select(db.topics)
          ..where((tbl) => tbl.active.equals(true) & tbl.archivedAt.isNull())
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)]))
        .get();
  }

  /// Topics that have been archived (no longer matched against incoming
  /// messages).
  Future<List<Topic>> getArchivedTopics(AppDatabase db) {
    return (db.select(db.topics)
          ..where((tbl) => tbl.active.equals(false) | tbl.archivedAt.isNotNull())
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.archivedAt)]))
        .get();
  }

  /// Marks a topic inactive and stamps `archivedAt`, removing it from future
  /// `CategorizationAgent` matching.
  Future<void> archiveTopic(AppDatabase db, int topicId) {
    return (db.update(db.topics)..where((tbl) => tbl.id.equals(topicId)))
        .write(
      TopicsCompanion(
        active: const Value(false),
        archivedAt: Value(DateTime.now()),
      ),
    );
  }
}

/// Convenience top-level functions mirroring `TopicsRepository`'s methods,
/// matching the simple call-signature style used elsewhere (see
/// `categorizeAndStore` in `categorization_agent.dart`).
Future<int> createTopic(
  AppDatabase db, {
  required String name,
  required String triggerDescription,
}) {
  return TopicsRepository().createTopic(
    db,
    name: name,
    triggerDescription: triggerDescription,
  );
}

Future<List<Topic>> getActiveTopics(AppDatabase db) {
  return TopicsRepository().getActiveTopics(db);
}

Future<List<Topic>> getArchivedTopics(AppDatabase db) {
  return TopicsRepository().getArchivedTopics(db);
}

Future<void> archiveTopic(AppDatabase db, int topicId) {
  return TopicsRepository().archiveTopic(db, topicId);
}
