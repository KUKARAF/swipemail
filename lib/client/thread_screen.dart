import 'package:flutter/material.dart';

import '../core/db/app_database.dart';
import 'compose_screen.dart';

/// Displays a single cached message: headers (from, subject, received date)
/// plus the cached snippet as the message body, with Reply/Forward actions.
///
/// NOTE: the current Drift schema only stores a `snippet` (not a full body),
/// so this screen renders whatever is cached. Fetching the full body
/// on-demand via IMAP is a future enhancement, out of scope here.
class ThreadScreen extends StatefulWidget {
  final AppDatabase db;
  final int messageId;

  const ThreadScreen({super.key, required this.db, required this.messageId});

  @override
  State<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends State<ThreadScreen> {
  bool _loading = true;
  Message? _message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final message = await (widget.db.select(widget.db.messages)
          ..where((tbl) => tbl.id.equals(widget.messageId)))
        .getSingleOrNull();
    if (!mounted) return;
    setState(() {
      _message = message;
      _loading = false;
    });
  }

  void _openCompose(ComposeMode mode) {
    final message = _message;
    if (message == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ComposeScreen(
          db: widget.db,
          accountId: message.accountId,
          mode: mode,
          originalMessage: message,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final message = _message;
    return Scaffold(
      appBar: AppBar(title: const Text('Message')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : message == null
              ? const Center(child: Text('Message not found'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      message.subject,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'From: ${message.fromName ?? message.fromAddress} '
                      '<${message.fromAddress}>',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Received: ${message.receivedAt}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const Divider(height: 32),
                    Text(message.snippet ?? '(no content cached)'),
                  ],
                ),
      bottomNavigationBar: message == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openCompose(ComposeMode.reply),
                        icon: const Icon(Icons.reply),
                        label: const Text('Reply'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openCompose(ComposeMode.forward),
                        icon: const Icon(Icons.forward),
                        label: const Text('Forward'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
