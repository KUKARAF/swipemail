/// Immutable configuration for a mail account
class MailAccountConfig {
  final String emailAddress;
  final String imapHost;
  final int imapPort;
  final String smtpHost;
  final int smtpPort;
  final String appPassword;
  final String? displayName;

  MailAccountConfig({
    required this.emailAddress,
    required this.imapHost,
    required this.imapPort,
    required this.smtpHost,
    required this.smtpPort,
    required this.appPassword,
    this.displayName,
  });

  MailAccountConfig.gmailDefaults({
    required String emailAddress,
    required String appPassword,
    String? displayName,
  }) : this(
          emailAddress: emailAddress,
          imapHost: 'imap.gmail.com',
          imapPort: 993,
          smtpHost: 'smtp.gmail.com',
          smtpPort: 465,
          appPassword: appPassword,
          displayName: displayName,
        );
}
