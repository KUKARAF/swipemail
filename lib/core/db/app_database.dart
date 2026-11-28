import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

part 'app_database.g.dart';

class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get emailAddress => text()();
  TextColumn get imapHost => text()();
  IntColumn get imapPort => integer()();
  TextColumn get smtpHost => text()();
  IntColumn get smtpPort => integer()();
  TextColumn get secureStorageKeyRef => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Messages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get accountId => integer().references(Accounts, #id)();
  IntColumn get uid => integer()();
  TextColumn get folder => text()();
  TextColumn get subject => text()();
  TextColumn get fromAddress => text()();
  TextColumn get fromName => text().nullable()();
  TextColumn get snippet => text().nullable()();
  DateTimeColumn get receivedAt => dateTime()();
  TextColumn get category => text().nullable()();
  RealColumn get categoryConfidence => real().nullable()();
  TextColumn get llmModelUsed => text().nullable()();
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
}

class Topics extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get triggerDescription => text()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  DateTimeColumn get archivedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class FavoriteContacts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get emailAddress => text().unique()();
  TextColumn get displayName => text().nullable()();
  TextColumn get biasCategory => text().withDefault(const Constant('friends'))();
  // One of the literal strings 'hidden' / 'visible' / 'important'. 'important'
  // triggers a push notification via `PriorityNotifyClient` when a message
  // from this contact is categorized (see `InboxSyncService`).
  TextColumn get visibility => text().withDefault(const Constant('visible'))();
}

/// Per-category visibility configuration. Rows are keyed by [name] (a
/// `category` string value, e.g. a `fixedCategories` entry or a learned
/// category from `PromptAdjustments`). A category with no row here defaults
/// to `'visible'` — see `CategoriesRepository.getVisibility`.
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  // One of the literal strings 'hidden' / 'visible' / 'important'.
  TextColumn get visibility => text().withDefault(const Constant('visible'))();
}

class PromptAdjustments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get category => text()();
  TextColumn get userCorrection => text()();
  TextColumn get exampleSubject => text().nullable()();
  TextColumn get exampleSnippet => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class LlmModels extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get modelId => text().unique()();
  TextColumn get displayName => text()();
  BoolColumn get isFeatured => boolean().withDefault(const Constant(false))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  // Independent from [isDefault]: [isDefault] marks the decision model used
  // by `CategorizationAgent`, while [isOversightDefault] marks the model
  // used by `PromptTweakAgent`'s agentic reasoning over swipe-left
  // corrections. Both can point at the same or different models.
  BoolColumn get isOversightDefault => boolean().withDefault(const Constant(false))();
  // Marks models reached via the Decisions API (`POST /v1/systemone`, a
  // calibrated-classifier endpoint) rather than the OpenAI-compatible chat
  // completions endpoint. `CategorizationAgent` branches on this flag to
  // decide which `LiteLlmClient` method to call.
  BoolColumn get isDecisionApi => boolean().withDefault(const Constant(false))();
}

@DriftDatabase(
  tables: [Accounts, Messages, Topics, FavoriteContacts, PromptAdjustments, LlmModels, Categories],
  daos: [],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// In-memory database, useful for widget/unit tests where there is no
  /// Android platform (path_provider) available to resolve a file path.
  AppDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.addColumn(llmModels, llmModels.isOversightDefault);
          }
          if (from < 3) {
            await m.addColumn(llmModels, llmModels.isDecisionApi);
          }
          if (from < 4) {
            await m.createTable(categories);
            await m.addColumn(favoriteContacts, favoriteContacts.visibility);
          }
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'app_database.sqlite'));

    if (Platform.isAndroid) {
      await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
    }

    return NativeDatabase.createInBackground(file);
  });
}
