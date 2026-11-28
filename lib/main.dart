import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mail/account_setup/account_setup_screen.dart';

void main() {
  runApp(const ProviderScope(child: SwipeMailApp()));
}

class SwipeMailApp extends StatelessWidget {
  const SwipeMailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SwipeMail',
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: const AccountSetupScreen(),
    );
  }
}
