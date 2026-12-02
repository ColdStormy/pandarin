import 'package:chinese_vocab/db.dart';
import 'package:chinese_vocab/dictionary.dart';
import 'package:chinese_vocab/pinyin.dart';
import 'package:chinese_vocab/session.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

VocabCard card(int id, String de, String py, String hz) =>
    VocabCard(id: id, lectureId: 1, german: de, pinyin: py, hanzi: hz);

final cards = [
  card(1, 'Hallo', 'nǐ hǎo', '你好'),
  card(2, 'Danke', 'xièxie', '谢谢'),
  card(3, 'Guten Morgen', "zǎo'ān", '早安'),
];

void main() {
  test('pinyin normalize', () {
    expect(normalize('nǐ hǎo'), normalize('ni3hao3'));
    expect(normalize('Ni3 Hao3'), normalize('nǐhǎo'));
    expect(normalize('lǜ'), normalize('lu:4'));
    expect(normalize('lv4'), normalize('lü4'));
    expect(normalize('ma5'), normalize('ma'));
    expect(normalize('ni3hao'), isNot(normalize('ni3hao3')));
    expect(normalize('ni2hao3'), isNot(normalize('ni3hao3')));
  });

  test('numbersToMarks', () {
    expect(numbersToMarks('ni3 hao3'), 'nǐ hǎo');
    expect(numbersToMarks('zhong1 guo2'), 'zhōng guó');
    expect(numbersToMarks('lu:4 se4'), 'lǜ sè');
    expect(numbersToMarks('gou3 dui4'), 'gǒu duì');
    expect(numbersToMarks('ma5'), 'ma');
  });

  test('cedict parse + search', () {
    final d = parseCedict('''
你好 你好 [ni3 hao3] /Hallo! (Int)/Guten Tag! (Int)/
你好嗎 你好吗 [ni3 hao3 ma5] /Wie geht es Dir? (Int)/
# comment
''');
    expect(d.length, 2);
    expect(d[1].simp, '你好吗');
    expect(search(d, '你好').first.simp, '你好');
    expect(search(d, 'nihao').single.simp, '你好');
    expect(search(d, 'hallo').single.defs.first, 'Hallo! (Int)');
  });

  test('direction: hint and swap rule', () {
    for (final a in Lang.values) {
      for (final b in Lang.values.where((l) => l != a)) {
        final d = Direction(a, b);
        expect({a, b, d.hint}, Lang.values.toSet());
        expect(d.withFrom(b).from, b);
        expect(d.withFrom(b).to, a);
        expect(d.withTo(a).to, a);
        expect(d.withTo(a).from, b);
        final third = d.hint;
        expect(d.withFrom(third).from, third);
        expect(d.withFrom(third).to, b);
      }
    }
  });

  test('checkAnswer', () {
    expect(checkAnswer(Lang.pinyin, 'ni hao', 'nǐ hǎo'), isTrue);
    expect(checkAnswer(Lang.pinyin, "ZAO AN", "zǎo'ān"), isTrue);
    expect(checkAnswer(Lang.pinyin, 'ni hau', 'nǐ hǎo'), isFalse);
    expect(checkAnswer(Lang.hanzi, '你好', '你好'), isTrue);
    expect(checkAnswer(Lang.hanzi, '你', '你好'), isFalse);
    expect(checkAnswer(Lang.german, 'tschuss', 'Tschüss!'), isTrue);
    expect(checkAnswer(Lang.german, 'guten tag', 'Hallo! (Int); Guten Tag! (Int)'), isTrue);
    expect(checkAnswer(Lang.german, 'hallo', 'Hallo (Int)'), isTrue);
    expect(checkAnswer(Lang.german, '  ', 'Hallo'), isFalse);
    expect(checkAnswer(Lang.pinyin, '?', '!'), isFalse);
  });

  test('session flow', () {
    final s = Session(Direction(Lang.hanzi, Lang.german), null, 'Deck', cards, shuffle: false);
    expect((s.total, s.done, s.finished), (3, 0, false));
    expect(s.current!.id, 1);

    expect(s.skip(), isTrue); // 1 goes to the end
    expect(s.current!.id, 2);

    expect(s.submit('falsch'), isFalse);
    expect(s.submit('danke'), isTrue); // right after a retry
    expect(s.skip(), isFalse); // answered cards can't be skipped
    s.advance();

    expect(s.current!.id, 3);
    s.reveal(); // revealed = wrong
    expect(s.submit('Guten Morgen'), isFalse); // already answered
    s.advance();

    expect(s.current!.id, 1);
    expect(s.submit('Hallo'), isTrue);
    s.advance();

    expect(s.finished, isTrue);
    expect((s.right, s.wrong, s.done), (2, 1, 3));
    expect(s.accuracy, closeTo(2 / 3, 1e-9));
    expect(s.results, {2: true, 3: false, 1: true});
  });

  test('session needs cards', () {
    expect(() => Session(Direction(Lang.hanzi, Lang.german), null, 'Deck', []), throwsArgumentError);
  });

  group('db', () {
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

    test('rejects incomplete cards', () async {
      final id = await d.createLecture('L', []);
      expect(() => d.saveCard(id, CardDraft('a', ' ', 'c')), throwsArgumentError);
      expect(() => d.createLecture(' ', []), throwsArgumentError);
    });
  });
}
