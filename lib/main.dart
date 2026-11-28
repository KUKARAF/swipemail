import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'client/inbox_screen.dart';
import 'core/db/app_database.dart';
import 'mail/account_setup/account_setup_screen.dart';

void main() {
  runApp(ProviderScope(child: SwipeMailApp(db: AppDatabase())));
}

class SwipeMailApp extends StatelessWidget {
  final AppDatabase db;

  const SwipeMailApp({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SwipeMail',
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: _StartupScreen(db: db),
    );
  }
}

/// Decides the initial screen: straight to the inbox if an account is
/// already set up, otherwise the account setup flow.
class _StartupScreen extends StatelessWidget {
  final AppDatabase db;

  const _StartupScreen({required this.db});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Account?>(
      future: db.select(db.accounts).getSingleOrNull(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final account = snapshot.data;
        if (account != null) {
          return InboxScreen(db: db, accountId: account.id);
        }

        return AccountSetupScreen(
          db: db,
          onConnected: (accountId) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => InboxScreen(db: db, accountId: accountId),
              ),
            );
          },
        );
      },
    );
  }
}
