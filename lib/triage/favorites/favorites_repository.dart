import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';

/// CRUD for favorite contacts (`FavoriteContacts` table).
///
/// `CategorizationAgent` reads these to short-circuit-match an incoming
/// message's `fromAddress` against `biasCategory` — see
/// `categorization_agent.dart`'s `_matchFavoriteContact`. Writes here must
/// keep that shape intact (`emailAddress` unique, `biasCategory` defaulting
/// to `'friends'`).
class FavoritesRepository {
  /// Inserts a new favorite contact and returns its row id. [emailAddress]
  /// is unique, so if the contact already exists its existing row id is
  /// returned instead of failing.
  Future<int> addFavorite(
    AppDatabase db, {
    required String emailAddress,
    String? displayName,
    String biasCategory = 'friends',
  }) async {
    final id = await db.into(db.favoriteContacts).insert(
          FavoriteContactsCompanion.insert(
            emailAddress: emailAddress,
            displayName: Value(displayName),
            biasCategory: Value(biasCategory),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    if (id != 0) return id;
    final existing = await (db.select(db.favoriteContacts)
          ..where((tbl) => tbl.emailAddress.equals(emailAddress)))
        .getSingle();
    return existing.id;
  }

  /// All favorite contacts.
  Future<List<FavoriteContact>> getFavorites(AppDatabase db) {
    return (db.select(db.favoriteContacts)
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.emailAddress)]))
        .get();
  }

  /// Deletes a favorite contact by its row id.
  Future<void> removeFavorite(AppDatabase db, int id) {
    return (db.delete(db.favoriteContacts)..where((tbl) => tbl.id.equals(id)))
        .go();
  }

  /// Updates the visibility ('hidden' / 'visible' / 'important') of the
  /// favorite contact with [favoriteId]. "important" means messages from
  /// this contact fire a priority-notify push notification — see
  /// `InboxSyncService`.
  Future<void> setContactVisibility(
    AppDatabase db,
    int favoriteId,
    String visibility,
  ) {
    return (db.update(db.favoriteContacts)
          ..where((tbl) => tbl.id.equals(favoriteId)))
        .write(FavoriteContactsCompanion(visibility: Value(visibility)));
  }
}

/// Convenience top-level functions mirroring `FavoritesRepository`'s
/// methods, matching the simple call-signature style used elsewhere (see
/// `categorizeAndStore` in `categorization_agent.dart`).
Future<int> addFavorite(
  AppDatabase db, {
  required String emailAddress,
  String? displayName,
  String biasCategory = 'friends',
}) {
  return FavoritesRepository().addFavorite(
    db,
    emailAddress: emailAddress,
    displayName: displayName,
    biasCategory: biasCategory,
  );
}

Future<List<FavoriteContact>> getFavorites(AppDatabase db) {
  return FavoritesRepository().getFavorites(db);
}

Future<void> removeFavorite(AppDatabase db, int id) {
  return FavoritesRepository().removeFavorite(db, id);
}
