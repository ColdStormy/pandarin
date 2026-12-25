import 'package:pandarin/db.dart';
import 'package:pandarin/screens/summary.dart';
import 'package:pandarin/session.dart';
import 'package:pandarin/ui/theme.dart';
import 'package:pandarin/ui/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

VocabCard card(int id, String de, String py, String hz) =>
    VocabCard(id: id, lectureId: 1, german: de, pinyin: py, hanzi: hz);

final cards = [
  card(1, 'Hallo', 'nǐ hǎo', '你好'),
  card(2, 'Danke', 'xièxie', '谢谢'),
  card(3, 'Tschüss', 'zàijiàn', '再见'),
];

/// A finished session in lecture order; true = typed correctly, false = revealed.
Session finished(List<bool> outcomes) {
  final s = Session(Direction(Lang.hanzi, Lang.german), 'Greetings',
      cards.take(outcomes.length).toList(),
      shuffle: false);
  for (final right in outcomes) {
    if (right) {
      s.submit(s.current!.german);
    } else {
      s.reveal();
    }
    s.advance();
  }
  return s;
}

Future<void> pumpSummary(WidgetTester t, List<bool> outcomes) async {
  t.view.physicalSize = const Size(780, 1688); // 390 x 844 logical
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    theme: buildTheme(),
    home: SummaryScreen(session: finished(outcomes), onHome: () {}),
  ));
}

void main() {
  setUpAll(() => AppText.useGoogleFonts = false);

  testWidgets('header, accuracy and counts', (t) async {
    await pumpSummary(t, [true, false, true]);
    expect(find.text('SESSION COMPLETE'), findsOneWidget);
    expect(find.text('Greetings'), findsOneWidget);
    expect(find.text('Hanzi → German'), findsOneWidget);
    expect(find.text('67%'), findsOneWidget);
    for (final label in ['cards', 'right', 'wrong']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('3'), findsOneWidget); // cards
    expect(find.text('2'), findsOneWidget); // right
    expect(find.text('1'), findsOneWidget); // wrong
  });

  testWidgets('table lists every word with a right/wrong marker', (t) async {
    final sem = t.ensureSemantics();
    await pumpSummary(t, [true, false, true]);
    expect(find.text('RESULT'), findsOneWidget);
    for (final s in ['Hallo', 'Danke', 'Tschüss', '你好', '谢谢', '再见']) {
      expect(find.text(s), findsOneWidget);
    }
    expect(find.byType(ResultBadge), findsNWidgets(3));
    expect(find.byIcon(Icons.check), findsNWidgets(2));
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.bySemanticsLabel('Right'), findsNWidgets(2));
    expect(find.bySemanticsLabel('Wrong'), findsOneWidget);
    sem.dispose();
  });

  testWidgets('all right is 100%, all wrong is 0%', (t) async {
    await pumpSummary(t, [true, true]);
    expect(find.text('100%'), findsOneWidget);

    await pumpSummary(t, [false, false]);
    await t.pump();
    expect(find.text('0%'), findsOneWidget);
  });

  testWidgets('cards left over from finishing early are not counted', (t) async {
    final s = Session(Direction(Lang.hanzi, Lang.german), 'Greetings', cards,
        shuffle: false);
    s.submit('Hallo');
    await t.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: SummaryScreen(session: s, onHome: () {}),
    ));
    expect(find.text('100%'), findsOneWidget);
    expect(find.byType(ResultBadge), findsOneWidget);
    expect(find.text('Danke'), findsNothing);
  });

  testWidgets('Back to home calls onHome', (t) async {
    var home = 0;
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: SummaryScreen(session: finished([true]), onHome: () => home++),
    ));
    await t.tap(find.text('Back to home'));
    expect(home, 1);
  });
}
