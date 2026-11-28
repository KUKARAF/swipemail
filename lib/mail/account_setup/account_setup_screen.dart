import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/mail_account.dart';
import '../../core/db/app_database.dart';
import '../../core/secure_storage/secrets_store.dart';

class AccountSetupScreen extends ConsumerStatefulWidget {
  final AppDatabase db;
  final void Function(int accountId)? onConnected;

  const AccountSetupScreen({super.key, required this.db, this.onConnected});

  @override
  ConsumerState<AccountSetupScreen> createState() => _AccountSetupScreenState();
}

class _AccountSetupScreenState extends ConsumerState<AccountSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onConnectPressed() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final appPassword = _passwordController.text.trim();

    try {
      final config = MailAccountConfig.gmailDefaults(
        emailAddress: email,
        appPassword: appPassword,
      );
      await SecretsStore().saveAppPassword(email, appPassword);

      final accountId = await widget.db.into(widget.db.accounts).insert(
            AccountsCompanion.insert(
              emailAddress: config.emailAddress,
              imapHost: config.imapHost,
              imapPort: config.imapPort,
              smtpHost: config.smtpHost,
              smtpPort: config.smtpPort,
              secureStorageKeyRef: config.emailAddress,
            ),
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connected')),
      );
      widget.onConnected?.call(accountId);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account Setup')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Connect your Gmail',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'SwipeMail connects over IMAP, the same way Cleanfox does — no Google sign-in review required. '
                'Enable 2-Step Verification on your Google account, then generate an App Password at '
                'myaccount.google.com/apppasswords and paste it below.',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an email address';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: 'App Password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an app password';
                  }
                  if (value.length != 16) {
                    return 'App password must be 16 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _onConnectPressed,
                child: const Text('Connect'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
