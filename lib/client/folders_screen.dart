import 'package:enough_mail/enough_mail.dart' show MimeMessage;
import 'package:flutter/material.dart';

import '../core/db/app_database.dart';
import '../core/secure_storage/secrets_store.dart';
import '../mail/imap_smtp_client.dart';
import '../mail/models/mail_account.dart';

/// Lists the account's real IMAP mailboxes/folders/labels (not just the
/// cached `INBOX` rows in Drift) and lets the user drill into any of them
/// to see a live-fetched (not cached) list of recent messages.
class FoldersScreen extends StatefulWidget {
  final AppDatabase db;
  final int accountId;

  const FoldersScreen({super.key, required this.db, required this.accountId});

  @override
  State<FoldersScreen> createState() => _FoldersScreenState();
}

class _FoldersScreenState extends State<FoldersScreen> {
  bool _loading = true;
  String? _error;
  List<String> _folders = const [];

  @override
  void initState() {
    super.initState();
    _loadFolders();
  }

  Future<MailAccountConfig> _buildAccountConfig() async {
    final account = await (widget.db.select(widget.db.accounts)
          ..where((tbl) => tbl.id.equals(widget.accountId)))
        .getSingleOrNull();
    if (account == null) {
      throw StateError('No account with id ${widget.accountId}');
    }

    final appPassword = await SecretsStore().readAppPassword(
      account.emailAddress,
    );
    if (appPassword == null) {
      throw StateError(
        'No app password stored for account ${account.emailAddress}',
      );
    }

    return MailAccountConfig(
      emailAddress: account.emailAddress,
      imapHost: account.imapHost,
      imapPort: account.imapPort,
      smtpHost: account.smtpHost,
      smtpPort: account.smtpPort,
      appPassword: appPassword,
    );
  }

  Future<void> _loadFolders() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final config = await _buildAccountConfig();
      final mailClient = MailClient(config);
      final folders = await mailClient.listFolderPaths();
      if (!mounted) return;
      setState(() {
        _folders = folders;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load folders: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Folders')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _folders.isEmpty
                  ? const Center(child: Text('No folders found'))
                  : ListView.builder(
                      itemCount: _folders.length,
                      itemBuilder: (context, index) {
                        final folder = _folders[index];
                        return ListTile(
                          leading: const Icon(Icons.folder_outlined),
                          title: Text(folder),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => _FolderMessagesScreen(
                                  db: widget.db,
                                  accountId: widget.accountId,
                                  folderPath: folder,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
    );
  }
}

/// Shows a live-fetched (not cached in Drift) list of recent messages for a
/// single IMAP folder/label. Rows are read-only summaries — tapping one just
/// shows a basic detail dialog, since these messages aren't backed by a
/// Drift row and so can't be opened in the full [ThreadScreen].
class _FolderMessagesScreen extends StatefulWidget {
  final AppDatabase db;
  final int accountId;
  final String folderPath;

  const _FolderMessagesScreen({
    required this.db,
    required this.accountId,
    required this.folderPath,
  });

  @override
  State<_FolderMessagesScreen> createState() => _FolderMessagesScreenState();
}

class _FolderMessagesScreenState extends State<_FolderMessagesScreen> {
  bool _loading = true;
  String? _error;
  List<MimeMessage> _messages = const [];

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final account = await (widget.db.select(widget.db.accounts)
          ..where((tbl) => tbl.id.equals(widget.accountId)))
        .getSingleOrNull();
    if (account == null) {
      if (!mounted) return;
      setState(() {
        _error = 'No account with id ${widget.accountId}';
        _loading = false;
      });
      return;
    }

    final appPassword = await SecretsStore().readAppPassword(
      account.emailAddress,
    );
    if (appPassword == null) {
      if (!mounted) return;
      setState(() {
        _error = 'No app password stored for account ${account.emailAddress}';
        _loading = false;
      });
      return;
    }

    final config = MailAccountConfig(
      emailAddress: account.emailAddress,
      imapHost: account.imapHost,
      imapPort: account.imapPort,
      smtpHost: account.smtpHost,
      smtpPort: account.smtpPort,
      appPassword: appPassword,
    );

    final mailClient = MailClient(config);
    try {
      await mailClient.connect();
      final messages = await mailClient.fetchRecentMessages(
        folder: widget.folderPath,
      );
      if (!mounted) return;
      setState(() {
        _messages = messages;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load messages: $e';
        _loading = false;
      });
    } finally {
      await mailClient.disconnect();
    }
  }

  void _showDetail(MimeMessage message) {
    final fromAddresses = message.from;
    final from = fromAddresses != null && fromAddresses.isNotEmpty
        ? (fromAddresses.first.personalName ?? fromAddresses.first.email)
        : (message.fromEmail ?? 'unknown');
    final subject = message.decodeSubject() ?? '(no subject)';
    final snippet = message.decodeTextPlainPart() ?? '';

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(subject),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('From: $from'),
              const SizedBox(height: 12),
              Text(snippet),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.folderPath)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _messages.isEmpty
                  ? const Center(child: Text('No messages in this folder'))
                  : ListView.builder(
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final message = _messages[index];
                        final fromAddresses = message.from;
                        final from = fromAddresses != null &&
                                fromAddresses.isNotEmpty
                            ? (fromAddresses.first.personalName ??
                                fromAddresses.first.email)
                            : (message.fromEmail ?? 'unknown');
                        final subject =
                            message.decodeSubject() ?? '(no subject)';
                        final snippet = message.decodeTextPlainPart();

                        return ListTile(
                          onTap: () => _showDetail(message),
                          title: Text(
                            from,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                subject,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              if (snippet != null && snippet.isNotEmpty)
                                Text(
                                  snippet,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                          isThreeLine: true,
                        );
                      },
                    ),
    );
  }
}
