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
        [('Greetings', 2), ('Empty', 0)]);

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

  test('cardsFor leaves out cards memorised in the given direction', () async {
    final id = await d.createLecture('L', [
      CardDraft('eins', 'yī', '一'),
      CardDraft('zwei', 'èr', '二'),
      CardDraft('drei', 'sān', '三'),
    ]);
    final [known, few, equal] = await d.cardsFor(id);
    final dir = Direction(Lang.hanzi, Lang.german);
    for (var i = 0; i < 5; i++) {
      if (i < 3) await d.recordResult(known.id, dir, true);
      if (i < 2) await d.recordResult(few.id, dir, true);
      await d.recordResult(equal.id, dir, i > 0); // 80%, not above
    }

    Future<List<int>> ids(Direction? hide) async =>
        [for (final c in await d.cardsFor(id, hide)) c.id];
    expect(await ids(dir), [few.id, equal.id]);
    expect(await ids(Direction(Lang.german, Lang.hanzi)), hasLength(3));
    expect(await ids(null), hasLength(3));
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
