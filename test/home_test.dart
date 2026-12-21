import 'dart:async';

import 'package:pandarin/db.dart';
import 'package:pandarin/screens/home.dart';
import 'package:pandarin/session.dart';
import 'package:pandarin/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

LectureInfo lecture(int id, String name, int cards) =>
    (lecture: Lecture(id: id, name: name), cardCount: cards);

VocabCard card(int id) => VocabCard(
    id: id, lectureId: 1, german: 'Hallo$id', pinyin: 'nǐ hǎo', hanzi: '你好');

final lectures = [lecture(1, 'Lecture A', 2), lecture(2, 'Lecture B', 1)];

class Harness {
  final started = <Session>[];
  final requested = <int?>[];
  final hidden = <Direction?>[];
  var cards = [card(1), card(2)];
  var settingsOpened = 0;

  Widget app(Stream<List<LectureInfo>> stream) => MaterialApp(
        theme: buildTheme(),
        home: HomeScreen(
          lectures: stream,
          loadCards: (id, hideMemorised) async {
            requested.add(id);
            hidden.add(hideMemorised);
            return cards;
          },
          onStart: started.add,
          onOpenSettings: () => settingsOpened++,
        ),
      );
}

Future<Harness> pumpHome(WidgetTester t,
    [Stream<List<LectureInfo>>? stream]) async {
  t.view.physicalSize = const Size(780, 1688); // 390 x 844 logical
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final h = Harness();
  await t.pumpWidget(h.app(stream ?? Stream.value(lectures)));
  await t.pump();
  return h;
}

Future<void> pickDeck(WidgetTester t, String name) async {
  await t.tap(find.byType(DropdownButton<int?>));
  await t.pumpAndSettle();
  await t.tap(find.text(name).last);
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() => AppText.useGoogleFonts = false);

  testWidgets('defaults: hanzi to german, all lectures, summed count', (t) async {
    final sem = t.ensureSemantics();
    await pumpHome(t);
    expect(find.bySemanticsLabel('Direction: Hanzi to German'), findsOneWidget);
    expect(find.text('All lectures').hitTestable(), findsOneWidget);
    expect(find.text('3 cards'), findsOneWidget);
    sem.dispose();
  });

  testWidgets('chips follow the swap rule', (t) async {
    final sem = t.ensureSemantics();
    await pumpHome(t);
    Future<void> tapChip(String key, String expected) async {
      await t.tap(find.byKey(ValueKey(key)));
      await t.pump();
      expect(find.bySemanticsLabel('Direction: $expected'), findsOneWidget);
    }

    await tapChip('from-german', 'German to Hanzi'); // swaps with "to"
    await tapChip('to-pinyin', 'German to Pinyin');
    await tapChip('from-pinyin', 'Pinyin to German'); // swaps again
    sem.dispose();
  });

  testWidgets('deck dropdown updates the count, incl. "All lectures"', (t) async {
    await pumpHome(t);
    await pickDeck(t, 'Lecture B');
    expect(find.text('1 card'), findsOneWidget);
    await pickDeck(t, 'All lectures');
    expect(find.text('3 cards'), findsOneWidget);
  });

  testWidgets('start builds a session from the chosen settings', (t) async {
    final h = await pumpHome(t);
    await t.tap(find.byKey(const ValueKey('to-pinyin')));
    await pickDeck(t, 'Lecture A');
    await t.tap(find.text('Start learning'));
    await t.pumpAndSettle();

    expect(h.requested, [1]);
    final s = h.started.single;
    expect((s.direction.from, s.direction.to), (Lang.hanzi, Lang.pinyin));
    expect((s.lectureId, s.deckName), (1, 'Lecture A'));
    expect(s.total, 2);
  });

  testWidgets('start uses null lecture id for all lectures', (t) async {
    final h = await pumpHome(t);
    await t.tap(find.text('Start learning'));
    await t.pumpAndSettle();
    expect(h.requested, [null]);
    expect(h.started.single.deckName, 'All lectures');
  });

  testWidgets('memory switch passes the direction and reports an empty result',
      (t) async {
    final h = await pumpHome(t);
    await t.tap(find.text('Start learning'));
    await t.pumpAndSettle();
    expect(h.hidden.single, isNull);

    h.cards = [];
    await t.ensureVisible(find.text('Memory'));
    await t.tap(find.text('Memory'));
    await t.pump();
    await t.ensureVisible(find.text('Start learning'));
    await t.tap(find.text('Start learning'));
    await t.pumpAndSettle();
    expect((h.hidden.last!.from, h.hidden.last!.to), (Lang.hanzi, Lang.german));
    expect(find.text('All cards are memorised for this direction.'),
        findsOneWidget);
    expect(h.started, hasLength(1));
  });

  testWidgets('empty deck disables start', (t) async {
    final h = await pumpHome(t, Stream.value([lecture(3, 'Empty', 0)]));
    expect(find.textContaining('No cards yet'), findsOneWidget);
    final ink = t.widget<InkWell>(
        find.ancestor(of: find.text('Start learning'), matching: find.byType(InkWell)));
    expect(ink.onTap, isNull);
    await t.tap(find.text('Start learning'), warnIfMissed: false);
    await t.pump();
    expect(h.started, isEmpty);
  });

  testWidgets('gear opens settings', (t) async {
    final h = await pumpHome(t);
    await t.tap(find.byTooltip('Settings'));
    expect(h.settingsOpened, 1);
  });

  testWidgets('a deleted lecture falls back to all lectures', (t) async {
    final c = StreamController<List<LectureInfo>>();
    addTearDown(c.close);
    await pumpHome(t, c.stream);
    // Stream events arrive after the pump returns; settle so the rebuild happens.
    c.add(lectures);
    await t.pumpAndSettle();
    await pickDeck(t, 'Lecture B');
    expect(find.text('1 card'), findsOneWidget);

    c.add([lectures.first]);
    await t.pumpAndSettle();
    expect(find.text('All lectures').hitTestable(), findsOneWidget);
    expect(find.text('2 cards'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
