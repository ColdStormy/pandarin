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
  final requested = <(Set<int>?, Lang, int, bool)>[];
  final offered = <DeckSelection>[];
  DeckSelection? choice;
  var settingsOpened = 0;
  final browsed = <BrowseChoice>[];

  Widget app(Stream<List<LectureInfo>> stream) => MaterialApp(
        theme: buildTheme(),
        home: HomeScreen(
          lectures: stream,
          loadCards: (ids, direction, count, {required memory}) async {
            requested.add((ids, direction.to, count, memory));
            return [card(1), card(2)];
          },
          onChooseDeck: (current) async {
            offered.add(current);
            return choice;
          },
          onStart: started.add,
          onBrowse: browsed.add,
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

Future<void> choose(WidgetTester t, Harness h, DeckSelection choice) async {
  h.choice = choice;
  await t.tap(find.byType(ListTile).first);
  await t.pumpAndSettle();
}

Future<void> start(WidgetTester t) async {
  await t.ensureVisible(find.text('Start learning'));
  await t.tap(find.text('Start learning'));
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() => AppText.useGoogleFonts = false);

  testWidgets('defaults: hanzi to german, all lectures, summed count', (t) async {
    final sem = t.ensureSemantics();
    await pumpHome(t);
    expect(find.bySemanticsLabel('Direction: Hanzi to German'), findsOneWidget);
    expect(find.text('3 cards from 2 lectures'), findsOneWidget);
    expect(find.text('Lecture A, Lecture B'), findsOneWidget);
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

  testWidgets('the summary follows the chosen selection', (t) async {
    final h = await pumpHome(t);
    await choose(t, h, (lectureIds: {2}, count: 20));
    expect(h.offered.single, (lectureIds: null, count: 20));
    expect(find.text('1 card from 1 lecture'), findsOneWidget);
    await choose(t, h, (lectureIds: null, count: 2));
    expect(find.text('2 cards from 2 lectures'), findsOneWidget);
  });

  testWidgets('start loads cards for the chosen settings', (t) async {
    final h = await pumpHome(t);
    await t.tap(find.byKey(const ValueKey('to-pinyin')));
    await choose(t, h, (lectureIds: {1}, count: 5));
    await start(t);

    final (ids, to, count, memory) = h.requested.single;
    expect((ids, to, count, memory), (ids, Lang.pinyin, 5, false));
    expect(ids, {1});
    final s = h.started.single;
    expect((s.direction.from, s.direction.to), (Lang.hanzi, Lang.pinyin));
    expect(s.deckName, 'Lecture A');
    expect(s.total, 2);
  });

  testWidgets('by default: 20 cards of all lectures, memory off', (t) async {
    final h = await pumpHome(t);
    await start(t);
    final (ids, _, count, memory) = h.requested.single;
    expect((ids, count, memory), (null, 20, false));
    expect(h.started.single.deckName, 'All lectures');

    await t.ensureVisible(find.text('Memory'));
    await t.tap(find.text('Memory'));
    await t.pump();
    await start(t);
    expect(h.requested.last.$4, isTrue);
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

  testWidgets('the cards bubble opens browsing, not a session', (t) async {
    final h = await pumpHome(t);
    await t.tap(find.byKey(const Key('browse-bubble')));
    expect(h.browsed, hasLength(1));
    expect(h.started, isEmpty);
  });

  testWidgets('the bubble stays clear of the start button', (t) async {
    for (final size in const [Size(360, 640), Size(390, 844)]) {
      await pumpHome(t);
      t.view.physicalSize = size * 2;
      await t.pumpAndSettle();
      final bubble = find.byKey(const Key('browse-bubble'));
      final start = find.ancestor(
          of: find.text('Start learning'), matching: find.byType(InkWell));
      final distance = (t.getCenter(bubble) - t.getCenter(start)).distance;
      // Both radii plus the 10 px ring around the start button, which is drawn
      // as wide as the shorter side of its box.
      expect(
          distance,
          greaterThanOrEqualTo(t.getSize(bubble).width / 2 +
              t.getSize(start).shortestSide / 2 +
              10),
          reason: '$size');
    }
  });

  testWidgets('gear opens settings', (t) async {
    final h = await pumpHome(t);
    await t.tap(find.byTooltip('Settings'));
    expect(h.settingsOpened, 1);
  });

  testWidgets('a deleted lecture falls back to all lectures', (t) async {
    final c = StreamController<List<LectureInfo>>();
    addTearDown(c.close);
    final h = await pumpHome(t, c.stream);
    // Stream events arrive after the pump returns; settle so the rebuild happens.
    c.add(lectures);
    await t.pumpAndSettle();
    await choose(t, h, (lectureIds: {2}, count: 20));
    expect(find.text('1 card from 1 lecture'), findsOneWidget);

    c.add([lectures.first]);
    await t.pumpAndSettle();
    expect(find.text('2 cards from 1 lecture'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
