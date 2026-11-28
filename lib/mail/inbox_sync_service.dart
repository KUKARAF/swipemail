import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../core/db/app_database.dart';
import '../core/secure_storage/secrets_store.dart';
import '../llm/categorization_agent.dart';
import '../notifications/priority_notify_client.dart';
import '../triage/categories/categories_repository.dart';
import 'imap_smtp_client.dart';
import 'models/mail_account.dart';

/// Syncs an account's inbox over IMAP into the local `Messages` table, and
/// kicks off categorization for any newly-inserted message.
class InboxSyncService {
  final SecretsStore _secretsStore;
  final PriorityNotifyClient _notifyClient;
  final CategoriesRepository _categoriesRepository;

  InboxSyncService({
    SecretsStore? secretsStore,
    PriorityNotifyClient? notifyClient,
    CategoriesRepository? categoriesRepository,
  })  : _secretsStore = secretsStore ?? SecretsStore(),
        _notifyClient = notifyClient ?? PriorityNotifyClient(),
        _categoriesRepository = categoriesRepository ?? CategoriesRepository();

  /// Builds a [MailClient] for the given [Account] row, loading its app
  /// password from secure storage (keyed by the account's email address,
  /// matching the convention used in `account_setup_screen.dart`).
  Future<MailClient> _buildMailClient(Account account) async {
    final appPassword = await _secretsStore.readAppPassword(
      account.emailAddress,
    );
    if (appPassword == null) {
      throw StateError(
        'No app password stored for account ${account.emailAddress}',
      );
    }

    final config = MailAccountConfig(
      emailAddress: account.emailAddress,
      imapHost: account.imapHost,
      imapPort: account.imapPort,
      smtpHost: account.smtpHost,
      smtpPort: account.smtpPort,
      appPassword: appPassword,
    );

    return MailClient(config);
  }

  /// Fetches recent messages for [accountId] and upserts them into the
  /// `Messages` table (deduped by `accountId` + `uid`). Newly-inserted
  /// messages are immediately categorized via [categorizeAndStore].
  Future<void> syncInbox(AppDatabase db, int accountId) async {
    final account = await (db.select(db.accounts)
          ..where((tbl) => tbl.id.equals(accountId)))
        .getSingleOrNull();
    if (account == null) {
      throw StateError('No account with id $accountId');
    }

    final mailClient = await _buildMailClient(account);

    try {
      await mailClient.connect();
      final messages = await mailClient.fetchRecentMessages();

      for (final mimeMessage in messages) {
        final uid = mimeMessage.uid;
        if (uid == null) continue;

        final existing = await (db.select(db.messages)
              ..where((tbl) =>
                  tbl.accountId.equals(accountId) & tbl.uid.equals(uid)))
            .getSingleOrNull();
        if (existing != null) {
          // Already cached. If a prior categorization attempt failed
          // (e.g. transient LLM error), retry it instead of leaving the
          // message stuck as uncategorized forever.
          if (existing.category == null) {
            await categorizeAndStore(db, existing.id);
          }
          continue;
        }

        final fromAddresses = mimeMessage.from;
        final fromAddress = fromAddresses != null && fromAddresses.isNotEmpty
            ? fromAddresses.first.email
            : (mimeMessage.fromEmail ?? 'unknown@unknown');
        final fromName = fromAddresses != null && fromAddresses.isNotEmpty
            ? fromAddresses.first.personalName
            : null;
        final subject = mimeMessage.decodeSubject() ?? '(no subject)';

        final plainText = mimeMessage.decodeTextPlainPart();
        final snippet = plainText != null && plainText.isNotEmpty
            ? plainText.substring(0, plainText.length > 200 ? 200 : plainText.length)
            : subject;

        final receivedAt = mimeMessage.decodeDate() ?? DateTime.now();

        final messageId = await db.into(db.messages).insert(
              MessagesCompanion.insert(
                accountId: accountId,
                uid: uid,
                folder: 'INBOX',
                subject: subject,
                fromAddress: fromAddress,
                fromName: Value(fromName),
                snippet: Value(snippet),
                receivedAt: receivedAt,
              ),
            );

        await categorizeAndStore(db, messageId);
        await _maybeNotify(db, messageId, fromAddress);
      }
    } finally {
      await mailClient.disconnect();
    }
  }

  /// After a message has been categorized, determines its *effective*
  /// visibility (a matching `FavoriteContacts` row's `visibility` overrides
  /// the category's visibility) and, if `'important'`, sends a
  /// priority-notify push notification. Notification failures (e.g. a bad
  /// token) are swallowed — they must never break mail sync.
  Future<void> _maybeNotify(AppDatabase db, int messageId, String fromAddress) async {
    try {
      final message = await (db.select(db.messages)
            ..where((tbl) => tbl.id.equals(messageId)))
          .getSingleOrNull();
      if (message == null) return;

      final favorite = await (db.select(db.favoriteContacts)
            ..where((tbl) => tbl.emailAddress.equals(fromAddress)))
          .getSingleOrNull();

      final effectiveVisibility = favorite != null
          ? favorite.visibility
          : await _categoriesRepository.getVisibility(
              db,
              message.category ?? '',
            );

      if (effectiveVisibility != 'important') return;

      await _notifyClient.sendNotification(
        title: message.subject,
        message: message.snippet,
        priority: 'high',
        source: 'swipemail',
      );
    } catch (e) {
      debugPrint('priority-notify: failed to send notification: $e');
    }
  }
}
