import 'package:drift/drift.dart';

import '../core/db/app_database.dart';
import '../core/secure_storage/secrets_store.dart';
import '../llm/categorization_agent.dart';
import 'imap_smtp_client.dart';
import 'models/mail_account.dart';

/// Syncs an account's inbox over IMAP into the local `Messages` table, and
/// kicks off categorization for any newly-inserted message.
class InboxSyncService {
  final SecretsStore _secretsStore;

  InboxSyncService({SecretsStore? secretsStore})
      : _secretsStore = secretsStore ?? SecretsStore();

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
      }
    } finally {
      await mailClient.disconnect();
    }
  }
}
