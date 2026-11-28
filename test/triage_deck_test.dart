import 'package:drift/drift.dart' hide isNull;
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swipemail/core/db/app_database.dart';
import 'package:swipemail/triage/swipe_deck/triage_deck_screen.dart';

void main() {
  late AppDatabase db;
  late int accountId;

  setUp(() async {
    db = AppDatabase.memory();
    accountId = await db.into(db.accounts).insert(AccountsCompanion.insert(
          emailAddress: 'test@example.com',
          imapHost: 'imap.example.com',
          imapPort: 993,
          smtpHost: 'smtp.example.com',
          smtpPort: 465,
          secureStorageKeyRef: 'test-key',
        ));
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> seedMessage({
    String subject = 'Hello there',
    String fromAddress = 'sender@example.com',
    String? category = 'friends',
  }) {
    return db.into(db.messages).insert(MessagesCompanion.insert(
          accountId: accountId,
          uid: 1,
          folder: 'INBOX',
          subject: subject,
          fromAddress: fromAddress,
          receivedAt: DateTime(2026, 11, 28),
          category: Value(category),
        ));
  }

  Future<void> pumpDeck(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      home: TriageDeckScreen(db: db, accountId: accountId),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> swipeTop(WidgetTester tester) async {
    await tester.drag(find.byType(CardSwiper), const Offset(0, -400));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> swipeRight(WidgetTester tester) async {
    await tester.drag(find.byType(CardSwiper), const Offset(400, 0));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> swipeLeft(WidgetTester tester) async {
    await tester.drag(find.byType(CardSwiper), const Offset(-400, 0));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> tapUndo(WidgetTester tester) async {
    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('cancelling the promote dialog keeps the card', (tester) async {
    await seedMessage();
    await pumpDeck(tester);

    await swipeTop(tester);
    expect(find.text('Promote this email'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Hello there'), findsOneWidget);
    expect(find.text('All caught up!'), findsNothing);
    expect(await db.select(db.favoriteContacts).get(), isEmpty);

    // The card can still be swiped again after cancelling.
    await swipeTop(tester);
    expect(find.text('Promote this email'), findsOneWidget);
  });

  testWidgets('cancelling the correction dialog keeps the card', (tester) async {
    await seedMessage();
    await pumpDeck(tester);

    await swipeLeft(tester);
    expect(find.text('What should this email be instead?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Hello there'), findsOneWidget);
    expect(await db.select(db.promptAdjustments).get(), isEmpty);
    final message = await db.select(db.messages).getSingle();
    expect(message.category, 'friends');
  });

  testWidgets('undo reverses a favorite promotion', (tester) async {
    await seedMessage();
    await pumpDeck(tester);

    await swipeTop(tester);
    await tester.tap(find.text('Add as favorite contact'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(await db.select(db.favoriteContacts).get(), hasLength(1));
    expect(find.text('All caught up!'), findsOneWidget);

    await tapUndo(tester);

    expect(await db.select(db.favoriteContacts).get(), isEmpty);
    expect(find.text('Hello there'), findsOneWidget);
    expect(find.text('All caught up!'), findsNothing);
  });

  testWidgets('undo reverses a topic promotion', (tester) async {
    await seedMessage(subject: 'Dentist appointment');
    await pumpDeck(tester);

    await swipeTop(tester);
    await tester.tap(find.text('Create important topic'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(await db.select(db.topics).get(), hasLength(1));

    await tapUndo(tester);

    expect(await db.select(db.topics).get(), isEmpty);
    expect(find.text('Dentist appointment'), findsOneWidget);
  });

  testWidgets('undo un-archives a right-swiped message', (tester) async {
    final id = await seedMessage();
    await pumpDeck(tester);

    await swipeRight(tester);
    var message = await (db.select(db.messages)
          ..where((tbl) => tbl.id.equals(id)))
        .getSingle();
    expect(message.isArchived, isTrue);

    await tapUndo(tester);

    message = await (db.select(db.messages)..where((tbl) => tbl.id.equals(id)))
        .getSingle();
    expect(message.isArchived, isFalse);
    expect(find.text('Hello there'), findsOneWidget);
  });

  testWidgets('undo reverses a swipe-left correction', (tester) async {
    final id = await seedMessage(category: 'sales_pitch');
    await pumpDeck(tester);

    await swipeLeft(tester);
    await tester.enterText(find.byType(TextField), 'billing_info');
    await tester.tap(find.text('Submit'));
    await tester.pump();
    // The oversight call fails fast in tests (no API key), exercising the
    // deterministic fallback path.
    await tester.pump(const Duration(seconds: 1));

    var message = await (db.select(db.messages)
          ..where((tbl) => tbl.id.equals(id)))
        .getSingle();
    expect(message.category, 'billing_info');
    expect(await db.select(db.promptAdjustments).get(), hasLength(1));

    await tapUndo(tester);

    message = await (db.select(db.messages)..where((tbl) => tbl.id.equals(id)))
        .getSingle();
    expect(message.category, 'sales_pitch');
    expect(await db.select(db.promptAdjustments).get(), isEmpty);
    expect(find.text('Hello there'), findsOneWidget);
  });

  testWidgets('undo button is disabled with no completed swipes', (tester) async {
    await seedMessage();
    await pumpDeck(tester);

    final button = tester.widget<TextButton>(
      find.ancestor(of: find.text('Undo'), matching: find.byType(TextButton)),
    );
    expect(button.onPressed, isNull);
  });
}
