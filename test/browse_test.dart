import 'package:pandarin/db.dart';
import 'package:pandarin/screens/browse.dart';
import 'package:pandarin/ui/theme.dart';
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

var exits = 0;

Future<void> pump(WidgetTester t,
    {bool germanFront = false,
    List<VocabCard>? data,
    Size size = const Size(390, 844)}) async {
  t.view.physicalSize = size * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  exits = 0;
  await t.pumpWidget(MaterialApp(
    theme: buildTheme(),
    home: BrowseScreen(
      cards: data ?? cards,
      deckName: 'Greetings',
      germanFront: germanFront,
      onExit: () => exits++,
    ),
  ));
}

Future<void> next(WidgetTester t) async {
  await t.tap(find.text('Next'));
  await t.pumpAndSettle();
}

Future<void> swipe(WidgetTester t, double dx) async {
  await t.drag(find.byKey(const Key('card')), Offset(dx, 0));
  await t.pumpAndSettle();
}

Future<void> press(WidgetTester t, LogicalKeyboardKey key) async {
  await t.sendKeyEvent(key);
  await t.pumpAndSettle();
}

void shows(String counter, {required bool german}) {
  final i = int.parse(counter.split(' ').first) - 1;
  expect(find.text(counter), findsOneWidget);
  expect(find.text(cards[i].german), german ? findsOneWidget : findsNothing);
  expect(find.text(cards[i].hanzi), german ? findsNothing : findsOneWidget);
  expect(find.text(cards[i].pinyin), german ? findsNothing : findsOneWidget);
}

void main() {
  setUpAll(() => AppText.useGoogleFonts = false);

  testWidgets('tap and Turn flip the card back and forth', (t) async {
    await pump(t);
    shows('1 / 3', german: false);
    await t.tap(find.byKey(const Key('card')));
    await t.pumpAndSettle();
    shows('1 / 3', german: true);
    await t.tap(find.text('Turn'));
    await t.pumpAndSettle();
    shows('1 / 3', german: false);
  });

  testWidgets('german on the front', (t) async {
    await pump(t, germanFront: true);
    shows('1 / 3', german: true);
    await t.tap(find.text('Turn'));
    await t.pumpAndSettle();
    shows('1 / 3', german: false);
  });

  testWidgets('next and swiping move; a new card shows its front', (t) async {
    await pump(t);
    await t.tap(find.text('Turn'));
    await t.pumpAndSettle();
    await next(t);
    shows('2 / 3', german: false);
    await swipe(t, -200);
    shows('3 / 3', german: false);
    await swipe(t, 200);
    shows('2 / 3', german: false);
  });

  testWidgets('a short drag neither moves nor turns', (t) async {
    await pump(t);
    await swipe(t, -50);
    shows('1 / 3', german: false);
  });

  testWidgets('the ends: nothing before the first, Finish on the last', (t) async {
    await pump(t);
    await swipe(t, 200);
    shows('1 / 3', german: false);
    // The card has sprung back to the middle.
    expect(t.getCenter(find.byKey(const Key('card'))).dx, 195);

    await next(t);
    await next(t);
    expect(find.text('Next'), findsNothing);
    await swipe(t, -200);
    shows('3 / 3', german: false);
    expect(exits, 0);
    await t.tap(find.text('Finish'));
    expect(exits, 1);
  });

  testWidgets('space turns, arrow keys move', (t) async {
    await pump(t);
    await press(t, LogicalKeyboardKey.space);
    shows('1 / 3', german: true);
    await press(t, LogicalKeyboardKey.arrowRight);
    shows('2 / 3', german: false);
    await press(t, LogicalKeyboardKey.arrowLeft);
    shows('1 / 3', german: false);
  });

  testWidgets('close leaves', (t) async {
    await pump(t);
    await t.tap(find.byTooltip('Close'));
    expect(exits, 1);
  });

  testWidgets('long texts fit a small screen', (t) async {
    final long = card(1, 'ein sehr langer Satz mit vielen Wörtern ' * 6,
        'yí ge hěn cháng de jùzi ' * 6, '一个很长的句子' * 6);
    await pump(t, data: [long], size: const Size(320, 480));
    expect(t.takeException(), isNull);
    await t.tap(find.text('Turn'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}
