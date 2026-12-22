import 'package:pandarin/answer_check.dart';
import 'package:pandarin/session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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

  test('one of several translations is enough', () {
    const german = 'Mitschüler/Kommilitone';
    expect(checkAnswer(Lang.german, 'Mitschüler', german), isTrue);
    expect(checkAnswer(Lang.german, 'kommilitone', german), isTrue);
    expect(checkAnswer(Lang.german, german, german), isTrue);
    expect(checkAnswer(Lang.german, 'Lehrer', german), isFalse);
    for (final s in ['Haus, Heim', 'Haus; Heim', 'Haus / Heim']) {
      expect(checkAnswer(Lang.german, 'heim', s), isTrue, reason: s);
      expect(checkAnswer(Lang.german, s, s), isTrue, reason: s);
    }
    expect(checkAnswer(Lang.german, 'du', 'du (informell, vertraut), Sie'), isTrue);
    expect(checkAnswer(Lang.german, 'vertraut', 'du (informell, vertraut)'), isFalse);
    expect(checkAnswer(Lang.pinyin, 'nin hao', 'nǐ hǎo, nín hǎo'), isTrue);
    expect(checkAnswer(Lang.hanzi, '您好', '你好/您好'), isTrue);
    expect(checkAnswer(Lang.hanzi, '您好', '你好、您好'), isTrue);
    expect(checkAnswer(Lang.hanzi, '好', '你好/您好'), isFalse);
    expect(checkAnswer(Lang.german, ',', 'Haus,'), isFalse);
  });
}
