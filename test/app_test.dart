import 'package:pandarin/app.dart';
import 'package:pandarin/db.dart';
import 'package:pandarin/ui/theme.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => AppText.useGoogleFonts = false);

  testWidgets('home, settings and a session run against a real database', (t) async {
    t.view.physicalSize = const Size(780, 1688); // 390 x 844 logical
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final db = AppDb(NativeDatabase.memory());
    await t.runAsync(() => db.createLecture('Greetings', [CardDraft('Hallo', 'nǐ hǎo', '你好')]));

    await t.pumpWidget(App(db: db));
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
    expect(find.text('1 card from 1 lecture'), findsOneWidget);

    await t.tap(find.text('1 card from 1 lecture'));
    await t.pump();
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();

    // Card browsing: bubble, setup, turn, finish, back on the start screen.
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await t.runAsync(() => Future.delayed(const Duration(milliseconds: 20)));
        await t.pumpAndSettle();
      }
    }

    await t.tap(find.bySemanticsLabel('Browse cards'));
    await settle();
    await t.tap(find.text('Greetings'));
    await t.pump();
    await t.tap(find.text('Start'));
    await settle();
    await t.tap(find.text('Turn'));
    await t.pumpAndSettle();
    expect(find.text('Hallo'), findsOneWidget);
    await t.tap(find.text('Finish'));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('Start learning'), findsOneWidget);
    // Browsing is not an answer: there are no statistics.
    expect(await t.runAsync(() => db.select(db.cardStats).get()), isEmpty);

    await t.tap(find.byTooltip('Settings'));
    await t.pumpAndSettle();
    await t.tap(find.text('Organize lectures'));
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
    expect(find.text('Greetings'), findsOneWidget);

    await t.pageBack();
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();

    await t.tap(find.bySemanticsLabel('Start learning'));
    // Picking the cards takes several queries, each needing real and fake time.
    for (var i = 0; i < 5; i++) {
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 20)));
      await t.pumpAndSettle();
    }
    expect(find.text('Translate into German'), findsOneWidget);

    await t.enterText(find.byType(TextField), 'Hallo');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();

    await t.tap(find.byTooltip('End session'));
    await t.pumpAndSettle();
    await t.tap(find.text('Back to home'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Settings'));
    await t.pumpAndSettle();
    await t.tap(find.text('Organize lectures'));
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
    await t.tap(find.text('Greetings'));
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);

    // Unmount first, then let drift's stream-cleanup timers run before closing.
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    await db.close();
  });
}
