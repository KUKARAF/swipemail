import 'package:flutter/material.dart';

import '../core/db/app_database.dart';
import '../core/secure_storage/secrets_store.dart';
import '../mail/imap_smtp_client.dart';
import '../mail/models/mail_account.dart';

enum ComposeMode { new_, reply, forward }

/// Single screen for composing a new message, replying to, or forwarding a
/// cached message. Always sends via [MailClient.sendNewMessage] (built
/// directly from form fields) rather than [MailClient.sendReply], since for
/// reply/forward we only have cached Drift fields for the original message,
/// not the full [MimeMessage] that `sendReply` needs.
class ComposeScreen extends StatefulWidget {
  final AppDatabase db;
  final int accountId;
  final ComposeMode mode;

  /// The cached original message, required for [ComposeMode.reply] and
  /// [ComposeMode.forward] to prefill recipient/subject.
  final Message? originalMessage;

  /// Optional AI-drafted body text (from `ReplyAgent.draftReply`) to seed the
  /// body field with, e.g. for the "read" AI-reply pill mode. When omitted,
  /// the body field falls back to the usual mode-based default (empty for
  /// reply/new, the forwarded-message quote for forward).
  final String? prefilledBody;

  const ComposeScreen({
    super.key,
    required this.db,
    required this.accountId,
    required this.mode,
    this.originalMessage,
    this.prefilledBody,
  });

  @override
  State<ComposeScreen> createState() => _ComposeScreenState();
}

class _ComposeScreenState extends State<ComposeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _secretsStore = SecretsStore();

  late final TextEditingController _toController;
  late final TextEditingController _ccController;
  late final TextEditingController _subjectController;
  late final TextEditingController _bodyController;

  bool _ccExpanded = false;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    final original = widget.originalMessage;

    String initialTo = '';
    String initialSubject = '';
    String initialBody = '';

    if (original != null) {
      final originalSubject = original.subject;
      switch (widget.mode) {
        case ComposeMode.reply:
          initialTo = original.fromAddress;
          initialSubject = originalSubject.toLowerCase().startsWith('re:')
              ? originalSubject
              : 'Re: $originalSubject';
          break;
        case ComposeMode.forward:
          initialSubject = originalSubject.toLowerCase().startsWith('fwd:')
              ? originalSubject
              : 'Fwd: $originalSubject';
          initialBody = '\n\n---------- Forwarded message ----------\n'
              'From: ${original.fromName ?? original.fromAddress} '
              '<${original.fromAddress}>\n'
              'Subject: $originalSubject\n\n'
              '${original.snippet ?? ''}';
          break;
        case ComposeMode.new_:
          break;
      }
    }

    _toController = TextEditingController(text: initialTo);
    _ccController = TextEditingController();
    _subjectController = TextEditingController(text: initialSubject);
    _bodyController = TextEditingController(
      text: widget.prefilledBody ?? initialBody,
    );
  }

  @override
  void dispose() {
    _toController.dispose();
    _ccController.dispose();
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  List<String> _parseAddresses(String raw) {
    return raw
        .split(',')
        .map((address) => address.trim())
        .where((address) => address.isNotEmpty)
        .toList();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _sending = true);

    MailClient? mailClient;
    try {
      final account = await (widget.db.select(widget.db.accounts)
            ..where((tbl) => tbl.id.equals(widget.accountId)))
          .getSingleOrNull();
      if (account == null) {
        throw StateError('No account with id ${widget.accountId}');
      }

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

      mailClient = MailClient(config);
      await mailClient.connect();
      await mailClient.sendNewMessage(
        from: account.emailAddress,
        to: _parseAddresses(_toController.text),
        cc: _parseAddresses(_ccController.text),
        subject: _subjectController.text.trim(),
        body: _bodyController.text,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Message sent')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send: $e')),
      );
    } finally {
      await mailClient?.disconnect();
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  String get _title {
    switch (widget.mode) {
      case ComposeMode.reply:
        return 'Reply';
      case ComposeMode.forward:
        return 'Forward';
      case ComposeMode.new_:
        return 'New message';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          IconButton(
            tooltip: 'Send',
            icon: _sending
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send),
            onPressed: _sending ? null : _send,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _toController,
              decoration: const InputDecoration(
                labelText: 'To',
                hintText: 'comma-separated addresses',
              ),
              validator: (value) {
                if (value == null || _parseAddresses(value).isEmpty) {
                  return 'At least one recipient is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            if (_ccExpanded)
              TextFormField(
                controller: _ccController,
                decoration: const InputDecoration(
                  labelText: 'Cc',
                  hintText: 'comma-separated addresses',
                ),
              )
            else
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => setState(() => _ccExpanded = true),
                  child: const Text('Add Cc'),
                ),
              ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _subjectController,
              decoration: const InputDecoration(labelText: 'Subject'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Subject is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _bodyController,
              decoration: const InputDecoration(
                labelText: 'Message',
                alignLabelWithHint: true,
              ),
              maxLines: 15,
              minLines: 8,
            ),
          ],
        ),
      ),
    );
  }
}
