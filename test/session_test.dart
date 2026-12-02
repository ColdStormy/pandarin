import 'package:pandarin/db.dart';
import 'package:pandarin/session.dart';
import 'package:flutter_test/flutter_test.dart';

VocabCard card(int id, String de, String py, String hz) =>
    VocabCard(id: id, lectureId: 1, german: de, pinyin: py, hanzi: hz);

final cards = [
  card(1, 'Hallo', 'nǐ hǎo', '你好'),
  card(2, 'Danke', 'xièxie', '谢谢'),
  card(3, 'Guten Morgen', "zǎo'ān", '早安'),
];

void main() {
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
}
