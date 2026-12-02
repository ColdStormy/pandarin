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
}
