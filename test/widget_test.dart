import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:swipemail/main.dart';

void main() {
  testWidgets('App boots to placeholder home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const SwipeMailApp());

    expect(find.text('SwipeMail'), findsOneWidget);
    expect(find.text('Account setup coming soon.'), findsOneWidget);
  });
}
