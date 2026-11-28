import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'client/inbox_screen.dart';
import 'core/db/app_database.dart';
import 'llm/model_registry.dart';
import 'mail/account_setup/account_setup_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  // Ensure the featured LLM models (incl. the default) exist before any
  // categorization/reply agent call relies on ModelRegistryRepository.getDefaultModel().
  await ModelRegistryRepository(db).seedFeaturedModels();
  runApp(ProviderScope(child: SwipeMailApp(db: db)));
}

class SwipeMailApp extends StatelessWidget {
  final AppDatabase db;

  const SwipeMailApp({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SwipeMail',
      theme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        brightness: Brightness.light,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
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
