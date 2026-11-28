import 'package:flutter_test/flutter_test.dart';

import 'package:swipemail/main.dart';

void main() {
  testWidgets('App boots to account setup screen', (WidgetTester tester) async {
    await tester.pumpWidget(const SwipeMailApp());

    expect(find.text('Connect your Gmail'), findsOneWidget);
  });
}
