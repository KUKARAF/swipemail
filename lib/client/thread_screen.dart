import 'package:flutter/material.dart';

import '../core/db/app_database.dart';
import '../core/secure_storage/secrets_store.dart';
import '../llm/reply_agent.dart';
import '../mail/imap_smtp_client.dart';
import '../mail/models/mail_account.dart';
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

  /// Whether the reply pill is showing its "AI mode" segments (👁 read /
  /// 🏎 YOLO) instead of the default (🧑 reply / 🤖 reply).
  bool _aiMode = false;

  /// True while an AI draft is being generated (read or YOLO), so the pill
  /// can show a spinner and ignore taps.
  bool _aiWorking = false;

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

  void _openCompose(ComposeMode mode, {String? prefilledBody}) {
    final message = _message;
    if (message == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ComposeScreen(
          db: widget.db,
          accountId: message.accountId,
          mode: mode,
          originalMessage: message,
          prefilledBody: prefilledBody,
        ),
      ),
    );
  }

  /// Builds the [MailAccountConfig] for the current message's account the
  /// same way [ComposeScreen] does: Drift `accounts` row + app password from
  /// [SecretsStore].
  Future<MailAccountConfig> _buildAccountConfig(Message message) async {
    final account = await (widget.db.select(widget.db.accounts)
          ..where((tbl) => tbl.id.equals(message.accountId)))
        .getSingleOrNull();
    if (account == null) {
      throw StateError('No account with id ${message.accountId}');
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

  Future<ReplyDraftResult> _draftAiReply(Message message) {
    return ReplyAgent(db: widget.db).draftReply(
      originalFromName: message.fromName ?? message.fromAddress,
      originalFromAddress: message.fromAddress,
      originalSubject: message.subject,
      originalSnippet: message.snippet ?? '',
      userIntent: null,
    );
  }

  Future<void> _handleAiRead() async {
    final message = _message;
    if (message == null) return;

    setState(() => _aiWorking = true);
    try {
      final result = await _draftAiReply(message);
      if (!mounted) return;
      setState(() {
        _aiWorking = false;
        _aiMode = false;
      });
      _openCompose(ComposeMode.reply, prefilledBody: result.draftText);
      if (result.calendarActionsTaken.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Calendar actions: ${result.calendarActionsTaken.join('; ')}',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _aiWorking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to draft AI reply: $e')),
      );
    }
  }

  Future<void> _handleAiYolo() async {
    final message = _message;
    if (message == null) return;

    setState(() => _aiWorking = true);
    MailClient? mailClient;
    try {
      final result = await _draftAiReply(message);

      final config = await _buildAccountConfig(message);
      mailClient = MailClient(config);
      await mailClient.connect();

      final originalSubject = message.subject;
      final subject = originalSubject.toLowerCase().startsWith('re:')
          ? originalSubject
          : 'Re: $originalSubject';

      await mailClient.sendNewMessage(
        from: config.emailAddress,
        to: [message.fromAddress],
        cc: const [],
        subject: subject,
        body: result.draftText,
      );

      if (!mounted) return;
      setState(() {
        _aiWorking = false;
        _aiMode = false;
      });

      final calendarNote = result.calendarActionsTaken.isNotEmpty
          ? ' Calendar actions: ${result.calendarActionsTaken.join('; ')}'
          : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('AI reply sent autonomously.$calendarNote')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _aiWorking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send AI reply: $e')),
      );
    } finally {
      await mailClient?.disconnect();
    }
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
                      child: _ReplyPill(
                        aiMode: _aiMode,
                        working: _aiWorking,
                        onHumanReply: () => _openCompose(ComposeMode.reply),
                        onAiReply: () => setState(() => _aiMode = true),
                        onRead: _handleAiRead,
                        onYolo: _handleAiYolo,
                        onCancelAiMode: () => setState(() => _aiMode = false),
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

/// Two-state pill button-group for the thread screen's reply action.
///
/// Default state shows 🧑 (human reply) and 🤖 (switch to AI mode) segments.
/// After tapping 🤖, the pill swaps in place to show 👁 (read: draft then
/// review before sending) and 🏎 (YOLO: draft then send autonomously), plus
/// a small "x" to cancel back to the default state.
class _ReplyPill extends StatelessWidget {
  final bool aiMode;
  final bool working;
  final VoidCallback onHumanReply;
  final VoidCallback onAiReply;
  final VoidCallback onRead;
  final VoidCallback onYolo;
  final VoidCallback onCancelAiMode;

  const _ReplyPill({
    required this.aiMode,
    required this.working,
    required this.onHumanReply,
    required this.onAiReply,
    required this.onRead,
    required this.onYolo,
    required this.onCancelAiMode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderColor = theme.colorScheme.outline;

    if (working) {
      return Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    final segments = aiMode
        ? [
            _PillSegment(emoji: '👁', label: 'Read', onTap: onRead),
            _PillSegment(emoji: '🏎', label: 'YOLO', onTap: onYolo),
          ]
        : [
            _PillSegment(emoji: '🧑', label: 'Reply', onTap: onHumanReply),
            _PillSegment(emoji: '🤖', label: 'AI reply', onTap: onAiReply),
          ];

    final pill = Container(
      height: 40,
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < segments.length; i++) ...[
            if (i > 0) VerticalDivider(width: 1, color: borderColor),
            Expanded(child: segments[i]),
          ],
        ],
      ),
    );

    if (!aiMode) {
      return pill;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Expanded(child: pill),
        IconButton(
          tooltip: 'Cancel AI reply',
          icon: const Icon(Icons.close),
          onPressed: onCancelAiMode,
        ),
      ],
    );
  }
}

/// A single tappable half of [_ReplyPill]: an emoji + short label.
class _PillSegment extends StatelessWidget {
  final String emoji;
  final String label;
  final VoidCallback onTap;

  const _PillSegment({
    required this.emoji,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
