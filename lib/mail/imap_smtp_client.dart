import 'package:enough_mail/enough_mail.dart';
import 'models/mail_account.dart';

class MailClient {
  final MailAccountConfig config;
  ImapClient? _imapClient;
  SmtpClient? _smtpClient;

  MailClient(this.config);

  Future<void> connect() async {
    _imapClient = ImapClient(isLogEnabled: false);
    await _imapClient!.connectToServer(
      config.imapHost,
      config.imapPort,
      isSecure: true,
    );
    await _imapClient!.login(config.emailAddress, config.appPassword);

    _smtpClient = SmtpClient(config.imapHost, isLogEnabled: false);
    await _smtpClient!.connectToServer(
      config.smtpHost,
      config.smtpPort,
      isSecure: true,
    );
    await _smtpClient!.ehlo();
    await _smtpClient!.authenticate(config.emailAddress, config.appPassword);
  }

  Future<List<MimeMessage>> fetchRecentMessages({
    String folder = 'INBOX',
    int count = 30,
  }) async {
    final imapClient = _requireImap();
    await imapClient.selectMailboxByPath(folder);
    final result = await imapClient.fetchRecentMessages(
      messageCount: count,
      criteria: '(UID FLAGS ENVELOPE BODY.PEEK[])',
    );
    return result.messages;
  }

  Future<void> moveToFolder(MimeMessage message, String targetFolderPath) async {
    final imapClient = _requireImap();
    final sequence = MessageSequence()..addSequenceId(message);
    await imapClient.move(sequence, targetMailboxPath: targetFolderPath);
  }

  /// Gmail archive semantics: a message with no labels other than
  /// `[Gmail]/All Mail` is "archived" (no longer in the Inbox).
  Future<void> markArchived(MimeMessage message) async {
    await moveToFolder(message, '[Gmail]/All Mail');
  }

  Future<void> markRead(MimeMessage message) async {
    final imapClient = _requireImap();
    final sequence = MessageSequence()..addSequenceId(message);
    await imapClient.store(sequence, [MessageFlags.seen]);
  }

  Future<void> sendReply(
    MimeMessage original,
    String replyText, {
    bool replyAll = false,
  }) async {
    final smtpClient = _requireSmtp();

    final builder = MessageBuilder.prepareReplyToMessage(
      original,
      MailAddress(null, config.emailAddress),
      replyAll: replyAll,
    );
    builder.text = replyText;
    final replyMessage = builder.buildMimeMessage();
    await smtpClient.sendMessage(replyMessage);
  }

  /// Builds and sends a plain-text message directly via [MessageBuilder],
  /// without requiring an original [MimeMessage] to reply to/forward. Used
  /// uniformly for new messages, replies and forwards by [ComposeScreen]
  /// since only cached Drift fields (not the full original MIME content)
  /// are available for replies/forwards in this app.
  Future<void> sendNewMessage({
    required String from,
    required List<String> to,
    List<String>? cc,
    required String subject,
    required String body,
  }) async {
    final smtpClient = _requireSmtp();

    final builder = MessageBuilder()
      ..from = [MailAddress(null, from)]
      ..to = to.map((address) => MailAddress(null, address)).toList()
      ..subject = subject
      ..text = body;
    if (cc != null && cc.isNotEmpty) {
      builder.cc = cc.map((address) => MailAddress(null, address)).toList();
    }

    final message = builder.buildMimeMessage();
    await smtpClient.sendMessage(message);
  }

  /// Connects, lists the account's IMAP mailboxes (folders/labels) and
  /// returns their paths, then disconnects. Used by [FoldersScreen] to show
  /// real server-side folders rather than the single cached `INBOX` folder
  /// stored in Drift.
  Future<List<String>> listFolderPaths() async {
    await connect();
    try {
      final imapClient = _requireImap();
      final mailboxes = await imapClient.listMailboxes(recursive: true);
      return mailboxes.map((mailbox) => mailbox.path).toList();
    } finally {
      await disconnect();
    }
  }

  Future<void> disconnect() async {
    if (_imapClient != null) {
      await _imapClient!.logout();
      _imapClient = null;
    }
    if (_smtpClient != null) {
      await _smtpClient!.quit();
      _smtpClient = null;
    }
  }

  ImapClient _requireImap() {
    final client = _imapClient;
    if (client == null) {
      throw StateError('IMAP client not connected. Call connect() first.');
    }
    return client;
  }

  SmtpClient _requireSmtp() {
    final client = _smtpClient;
    if (client == null) {
      throw StateError('SMTP client not connected. Call connect() first.');
    }
    return client;
  }
}
