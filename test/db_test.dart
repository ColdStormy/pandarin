import 'dart:math';

import 'package:pandarin/db.dart';
import 'package:pandarin/session.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDb d;
  setUp(() => d = AppDb(NativeDatabase.memory()));
  tearDown(() => d.close());

  test('lectures, counts, cascade, cardsFor', () async {
    final a = await d.createLecture(' Greetings ', [
      CardDraft('Hallo', 'nǐ hǎo', '你好'),
      CardDraft('Danke', 'xièxie', '谢谢'),
    ]);
    final b = await d.createLecture('Empty', []);

    var l = await d.watchLectures().first;
    expect([for (final x in l) (x.lecture.name, x.cardCount)],
        [('Empty', 0), ('Greetings', 2)]);

    await d.renameLecture(b, 'Numbers');
    await d.saveCard(b, CardDraft('eins', 'yī', '一'));
    expect((await d.cardsFor(null)).length, 3);
    expect((await d.cardsFor(b)).single.hanzi, '一');

    final first = (await d.watchCards(a).first).first;
    await d.saveCard(a, CardDraft('Hi', 'nǐ hǎo', '你好'), id: first.id);
    expect((await d.watchCards(a).first).first.german, 'Hi');

    await d.removeCard(first.id);
    expect((await d.watchCards(a).first).length, 1);

    await d.deleteLecture(a);
    expect((await d.cardsFor(null)).single.hanzi, '一'); // a's cards cascaded
    l = await d.watchLectures().first;
    expect([for (final x in l) (x.lecture.name, x.cardCount)], [('Numbers', 1)]);
  });

  test('lectures are listed in alphanumerical order', () async {
    for (final name in ['Lesson 10', 'zoo', 'Übung', 'lesson 2', 'Animals']) {
      await d.createLecture(name, []);
    }
    final l = await d.watchLectures().first;
    expect([for (final x in l) x.lecture.name],
        ['Animals', 'lesson 2', 'Lesson 10', 'Übung', 'zoo']);
  });

  test('importLecture creates, then replaces cards of the same name', () async {
    await d.importLecture(' L ', [CardDraft('eins', 'yī', '一')]);
    final id = (await d.watchLectures().first).single.lecture.id;
    await d.renameLecture(id, 'L'); // trimmed name matches on re-import

    await d.importLecture('L', [
      CardDraft('zwei', 'èr', '二'),
      CardDraft('drei', 'sān', '三'),
    ]);
    final l = await d.watchLectures().first;
    expect([for (final x in l) (x.lecture.id, x.cardCount)], [(id, 2)]);
    expect([for (final c in await d.cardsFor(id)) c.hanzi], ['二', '三']);
  });

  test('scores combine the directions; counters are per direction', () async {
    final id = await d.createLecture('L', [
      CardDraft('eins', 'yī', '一'),
      CardDraft('zwei', 'èr', '二'),
    ]);
    final card = (await d.cardsFor(id)).first.id;
    final a = Direction(Lang.hanzi, Lang.german);
    final b = Direction(Lang.german, Lang.hanzi);

    await d.recordResult(card, a, true);
    await d.recordResult(card, a, true);
    await d.recordResult(card, b, false);

    final stats = await d.select(d.cardStats).get();
    expect({for (final s in stats) (s.fromLang, s.positive, s.negative)},
        {(Lang.hanzi, 2, 0), (Lang.german, 0, 1)});
    expect(await d.watchScores(id).first, {card: 67});

    await d.removeCard(card);
    expect(await d.select(d.cardStats).get(), isEmpty);
  });

  test('re-import keeps the statistics of unchanged cards', () async {
    final one = CardDraft('eins', 'yī', '一');
    await d.importLecture('L', [one, CardDraft('zwei', 'èr', '二')]);
    final id = (await d.watchLectures().first).single.lecture.id;
    for (final c in await d.cardsFor(id)) {
      await d.recordResult(c.id, Direction(Lang.hanzi, Lang.german), true);
    }

    await d.importLecture('L', [CardDraft('two', 'èr', '二'), one]);
    final kept = (await d.cardsFor(id)).last.id;
    expect(await d.watchScores(id).first, {kept: 100});
  });

  test('threshold defaults to 80 and can be changed', () async {
    expect(await d.watchThreshold().first, 80);
    await d.setThreshold(50);
    await d.setThreshold(60);
    expect(await d.watchThreshold().first, 60);
  });

  test('browseCards keeps lecture name order, then the order added', () async {
    final ten = await d.createLecture('Lesson 10', [CardDraft('zehn', 'shí', '十')]);
    final two = await d.createLecture('Lesson 2', [
      CardDraft('zwei', 'èr', '二'),
      CardDraft('eins', 'yī', '一'),
    ]);
    await d.createLecture('Other', [CardDraft('drei', 'sān', '三')]);

    expect([for (final c in await d.browseCards({ten, two})) c.german],
        ['zwei', 'eins', 'zehn']);
    expect(await d.browseCards({}), isEmpty);
  });

  test('pickCards takes only the chosen lectures, up to the count', () async {
    final drafts = [CardDraft('eins', 'yī', '一'), CardDraft('zwei', 'èr', '二')];
    final a = await d.createLecture('A', drafts);
    final b = await d.createLecture('B', drafts);
    await d.createLecture('C', drafts);
    final dir = Direction(Lang.hanzi, Lang.german);

    Future<List<VocabCard>> pick(Set<int>? ids, int n) =>
        d.pickCards(ids, dir, n, memory: false);
    expect(await pick(null, 99), hasLength(6));
    expect(await pick(null, 4), hasLength(4));
    final two = await pick({a, b}, 99);
    expect({for (final c in two) c.lectureId}, {a, b});
    expect({for (final c in two) c.id}, hasLength(4));
  });

  test('pickCards with memory fills with memorised cards only at the end',
      () async {
    final id = await d.createLecture('L', [
      CardDraft('eins', 'yī', '一'),
      CardDraft('zwei', 'èr', '二'),
      CardDraft('drei', 'sān', '三'),
      CardDraft('vier', 'sì', '四'),
    ]);
    final [known, few, equal, fresh] = await d.cardsFor(id);
    final dir = Direction(Lang.hanzi, Lang.german);
    for (var i = 0; i < 5; i++) {
      if (i < 3) await d.recordResult(known.id, dir, true);
      if (i < 2) await d.recordResult(few.id, dir, true); // too few answers
      await d.recordResult(equal.id, dir, i > 0); // 80%, not above
    }
    final rng = Random(1);

    Future<Set<int>> ids(Direction direction, int n) async => {
          for (final c in await d.pickCards(null, direction, n,
              memory: true, random: rng))
            c.id
        };
    for (var i = 0; i < 20; i++) {
      expect(await ids(dir, 3), {few.id, equal.id, fresh.id});
    }
    expect(await ids(dir, 4), hasLength(4));
    // Statistics of one direction do not count in another.
    final other = Direction(Lang.german, Lang.hanzi);
    final seen = <int>{};
    for (var i = 0; i < 50; i++) {
      seen.addAll(await ids(other, 1));
    }
    expect(seen, contains(known.id));
  });

  test('pickCards prefers weak cards but never rules one out', () async {
    final id = await d.createLecture('L', [
      CardDraft('eins', 'yī', '一'),
      CardDraft('zwei', 'èr', '二'),
    ]);
    final [weak, strong] = await d.cardsFor(id);
    final dir = Direction(Lang.hanzi, Lang.german);
    await d.recordResult(weak.id, dir, false);
    await d.recordResult(strong.id, dir, true);
    final rng = Random(1);

    var weakFirst = 0;
    for (var i = 0; i < 600; i++) {
      final [c] = await d.pickCards(null, dir, 1, memory: false, random: rng);
      if (c.id == weak.id) weakFirst++;
    }
    expect(weakFirst, inInclusiveRange(520, 580)); // expected 11 of 12: 550
  });

  test('the two settings do not overwrite each other', () async {
    await d.setMinAnswers(5);
    expect(await d.watchThreshold().first, 80);
    await d.setThreshold(60);
    expect(await d.watchMinAnswers().first, 5);
    await d.setMinAnswers(2);
    expect(await d.watchThreshold().first, 60);
  });

  test('rejects incomplete cards', () async {
    final id = await d.createLecture('L', []);
    expect(() => d.saveCard(id, CardDraft('a', ' ', 'c')), throwsArgumentError);
    expect(() => d.createLecture(' ', []), throwsArgumentError);
  });
}
