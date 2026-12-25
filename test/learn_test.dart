import 'package:pandarin/db.dart';
import 'package:pandarin/screens/learn.dart';
import 'package:pandarin/session.dart';
import 'package:pandarin/ui/theme.dart';
import 'package:pandarin/ui/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

VocabCard card(int id, String de, String py, String hz) =>
    VocabCard(id: id, lectureId: 1, german: de, pinyin: py, hanzi: hz);

final cards = [
  card(1, 'Hallo', 'nǐ hǎo', '你好'),
  card(2, 'Danke', 'xièxie', '谢谢'),
  card(3, 'Tschüss', 'zàijiàn', '再见'),
];

class Harness {
  Harness(this.session);
  final Session session;
  var exits = 0;
  final finished = <Session>[];
  final answers = <(int, bool)>[];
}

Future<Harness> pumpLearn(
  WidgetTester t, {
  Direction? direction,
  List<VocabCard>? data,
}) async {
  t.view.physicalSize = const Size(780, 1688); // 390 x 844 logical
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);

  final h = Harness(Session(direction ?? Direction(Lang.hanzi, Lang.german), 'Greetings',
      data ?? cards,
      shuffle: false));
  await t.pumpWidget(MaterialApp(
    theme: buildTheme(),
    home: LearnScreen(
      session: h.session,
      onExit: () => h.exits++,
      onFinished: h.finished.add,
      onResult: (id, correct) => h.answers.add((id, correct)),
    ),
  ));
  return h;
}

Future<void> type(WidgetTester t, String text) async {
  await t.enterText(find.byType(TextField), text);
  await t.pump();
}

Finder button(String label) => find.widgetWithText(FilledButton, label);

Future<void> tapButton(WidgetTester t, String label) async {
  await t.tap(button(label));
  await t.pump();
}

/// Lets the 1.2 s auto-advance and the burst animation run out.
Future<void> finishCorrect(WidgetTester t) async {
  await t.pump(const Duration(milliseconds: 1300));
  await t.pump(const Duration(seconds: 1));
  await t.pump();
}

/// Starting on blank card space, so the drag cannot hit the text field.
Future<void> dragCard(WidgetTester t, double dx) => t.dragFrom(
    t.getTopLeft(find.byKey(const Key('card'))) + const Offset(195, 50),
    Offset(dx, 0));

void main() {
  setUpAll(() => AppText.useGoogleFonts = false);

  testWidgets('initial state', (t) async {
    await pumpLearn(t);
    expect(find.text('你好'), findsOneWidget);
    expect(find.text('Translate into German'), findsOneWidget);
    expect(find.text('Hanzi → German'), findsOneWidget);
    expect(find.text('Greetings'), findsOneWidget);
    expect(find.text('0 / 3 cards'), findsOneWidget);
    expect(button('Check'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Show hint'), findsOneWidget);
  });

  testWidgets('wrong, retry, correct, auto-advance', (t) async {
    final h = await pumpLearn(t);
    await type(t, 'falsch');
    await tapButton(t, 'Check');
    expect(find.textContaining('Not quite'), findsOneWidget);
    expect(button('Show answer'), findsOneWidget); // text unchanged

    await type(t, 'hallo');
    expect(button('Check'), findsOneWidget); // text changed
    await tapButton(t, 'Check');
    expect(find.text('Correct!'), findsOneWidget);
    expect(t.widget<FilledButton>(button('Correct')).onPressed, isNull);
    expect(h.session.results, {1: true});
    expect(h.answers, [(1, true)]); // the wrong try does not count
    expect(find.text('Skip'), findsNothing);

    await finishCorrect(t);
    expect(find.text('谢谢'), findsOneWidget);
    expect(find.text('1 / 3 cards'), findsOneWidget);
  });

  testWidgets('show answer counts as wrong, then next card', (t) async {
    final h = await pumpLearn(t);
    await type(t, 'falsch');
    await tapButton(t, 'Check');
    await tapButton(t, 'Show answer');
    expect(find.text('ANSWER'), findsOneWidget);
    expect(find.text('Hallo'), findsOneWidget);
    expect(h.session.results, {1: false});
    expect(h.answers, [(1, false)]);
    expect(button('Next card'), findsOneWidget);

    await tapButton(t, 'Next card');
    expect(find.text('谢谢'), findsOneWidget);
    expect(find.text('1 / 3 cards'), findsOneWidget);
  });

  testWidgets('"I don\'t know" reveals the answer without a try', (t) async {
    final h = await pumpLearn(t);
    final link = find.text('I don\'t know · show answer');

    await type(t, 'x');
    expect(link, findsNothing);
    await type(t, '');
    await t.tap(link);
    await t.pump();

    expect(link, findsNothing);
    expect(find.text('ANSWER'), findsOneWidget);
    expect(h.answers, [(1, false)]);
    final field = t.widget<TextField>(find.byType(TextField));
    expect(field.decoration!.fillColor, AppColors.surface);
    expect(field.decoration!.hintText, isNull);

    await tapButton(t, 'Next card');
    expect(link, findsOneWidget);
  });

  testWidgets('enter on an empty field does not reveal', (t) async {
    final h = await pumpLearn(t);
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pump();
    expect(find.text('ANSWER'), findsNothing);
    expect(h.answers, isEmpty);
  });

  testWidgets('enter moves on after the answer is revealed', (t) async {
    final h = await pumpLearn(t);
    await type(t, 'falsch');
    await tapButton(t, 'Check');
    await tapButton(t, 'Show answer');
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump();
    expect(h.session.done, 1);
    expect(find.text('谢谢'), findsOneWidget);
  });

  testWidgets('arrow keys swipe the card only while the answer box is empty', (t) async {
    final h = await pumpLearn(t);
    await type(t, 'hal');
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft); // moves the caret
    await t.pump(const Duration(milliseconds: 300));
    expect(h.session.current!.id, 1);

    await type(t, '');
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump(const Duration(milliseconds: 300));
    await t.pump();
    expect(h.session.current!.id, 2);
    expect(h.session.done, 0);
  });

  testWidgets('last card ends in the finished panel', (t) async {
    final h = await pumpLearn(t, data: [cards.first]);
    expect(find.text('Skip'), findsNothing); // nothing to skip to
    await type(t, 'x');
    await tapButton(t, 'Check');
    await tapButton(t, 'Show answer');
    expect(button('Finish'), findsOneWidget);
    await tapButton(t, 'Finish');

    expect(find.text('Session complete'), findsOneWidget);
    expect(find.text('1 of 1 cards done'), findsOneWidget);
    await t.tap(find.text('View summary'));
    expect(h.finished, [h.session]);
  });

  testWidgets('skip sends the card to the end without counting it', (t) async {
    final h = await pumpLearn(t);
    await t.tap(find.text('Skip'));
    await t.pump(const Duration(milliseconds: 300));
    await t.pump();
    expect(h.session.current!.id, 2);
    expect(find.text('谢谢'), findsOneWidget);
    expect(find.text('0 / 3 cards'), findsOneWidget);
    expect(h.answers, [(1, false)]);
  });

  testWidgets('the last remaining card cannot be skipped', (t) async {
    final h = await pumpLearn(t, data: cards.take(2).toList());
    expect(find.text('Skip'), findsOneWidget);
    await type(t, 'hallo');
    await tapButton(t, 'Check');
    await finishCorrect(t);
    expect(h.session.current!.id, 2);
    expect(find.text('Skip'), findsNothing);
  });

  testWidgets('swipe past the threshold skips, a short drag does not', (t) async {
    final h = await pumpLearn(t);
    await dragCard(t, -60);
    await t.pumpAndSettle();
    expect(h.session.current!.id, 1);

    await dragCard(t, -200);
    await t.pump(const Duration(milliseconds: 300));
    await t.pump();
    expect(h.session.current!.id, 2);
    expect(h.session.done, 0);
  });

  testWidgets('hint shows the third language and resets per card', (t) async {
    await pumpLearn(t);
    await t.tap(find.text('Show hint'));
    await t.pump();
    expect(find.text('HINT · PINYIN'), findsOneWidget);
    expect(find.text('nǐ hǎo'), findsOneWidget);
    expect(find.text('Show hint'), findsNothing);

    await type(t, 'hallo');
    await tapButton(t, 'Check');
    expect(find.text('HINT · PINYIN'), findsOneWidget); // stays after answering
    await finishCorrect(t);
    expect(find.text('HINT · PINYIN'), findsNothing);
    expect(find.text('Show hint'), findsOneWidget);
  });

  testWidgets('tapping the revealed hint hides it again', (t) async {
    await pumpLearn(t);
    await t.tap(find.text('Show hint'));
    await t.pump();
    await t.tap(find.text('nǐ hǎo'));
    await t.pump();
    expect(find.text('HINT · PINYIN'), findsNothing);
    expect(find.text('nǐ hǎo'), findsNothing);

    await t.tap(find.text('Show hint'));
    await t.pump();
    expect(find.text('nǐ hǎo'), findsOneWidget);
  });

  testWidgets('german to hanzi needs the exact characters', (t) async {
    final h = await pumpLearn(t, direction: Direction(Lang.german, Lang.hanzi));
    expect(find.text('Hallo'), findsOneWidget);
    expect(find.text('Type the Hanzi…'), findsOneWidget);

    await type(t, '你');
    await tapButton(t, 'Check');
    expect(h.session.results, isEmpty);
    expect(find.textContaining('Not quite'), findsOneWidget);

    await type(t, '你好');
    await tapButton(t, 'Check');
    expect(find.text('Correct!'), findsOneWidget);
    await finishCorrect(t);
  });

  testWidgets('close button can finish, abort or cancel', (t) async {
    final h = await pumpLearn(t);
    final close = find.byTooltip('End session');
    final finish = button('Finish session');

    // Nothing done yet: there is nothing to finish.
    await t.tap(close);
    await t.pumpAndSettle();
    expect(t.widget<FilledButton>(finish).onPressed, isNull);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect((h.exits, h.finished.length), (0, 0));

    await t.tap(find.text('I don\'t know · show answer'));
    await t.pump();
    await t.tap(close);
    await t.pumpAndSettle();
    expect(find.textContaining('1 of 3 cards done'), findsOneWidget);
    // Enter must not move the card behind the dialog.
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(h.session.current!.id, 1);
    await t.tap(finish);
    await t.pumpAndSettle();
    expect((h.exits, h.finished.length), (0, 1));

    await t.tap(close);
    await t.pumpAndSettle();
    await t.tap(find.text('Abort session'));
    await t.pumpAndSettle();
    expect((h.exits, h.finished.length), (1, 1));
  });

  testWidgets('system back asks too', (t) async {
    await pumpLearn(t);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('End session?'), findsOneWidget);
  });

  testWidgets('a correct card waits while the dialog is open', (t) async {
    final h = await pumpLearn(t);
    await type(t, 'Hallo');
    await tapButton(t, 'Check');
    await t.tap(find.byTooltip('End session'));
    await t.pump(const Duration(seconds: 3));
    expect(h.session.current!.id, 1);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(h.session.current!.id, 2);
  });

  testWidgets('keyboard done submits', (t) async {
    await pumpLearn(t);

    await type(t, 'Hallo');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pump();
    expect(find.text('Correct!'), findsOneWidget);
    await finishCorrect(t);
  });
}
