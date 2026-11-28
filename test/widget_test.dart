import 'package:flutter_test/flutter_test.dart';

import 'package:swipemail/core/db/app_database.dart';
import 'package:swipemail/main.dart';

void main() {
  testWidgets('App boots to account setup screen', (WidgetTester tester) async {
    await tester.pumpWidget(SwipeMailApp(db: AppDatabase.memory()));
    // The startup screen resolves an async DB query before showing the
    // account setup form; avoid pumpAndSettle since a CircularProgressIndicator
    // animates indefinitely while that query is pending.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Connect your Gmail'), findsOneWidget);
  });
}
