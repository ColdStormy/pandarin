import 'package:chinese_vocab/csv_io.dart';
import 'package:chinese_vocab/db.dart';
import 'package:flutter_test/flutter_test.dart';

VocabCard card(String hz, String py, String de) =>
    VocabCard(id: 1, lectureId: 1, hanzi: hz, pinyin: py, german: de);

void main() {
  test('round trip keeps commas, quotes and umlauts', () {
    final src = [
      card('你好', 'nǐ hǎo', 'hallo'),
      card('饿', 'è', 'hungrig, "leer"; Größe'),
    ];
    final r = parseLectureCsv(lectureToCsv(src));
    expect(r.skipped, 0);
    expect([for (final c in r.cards) (c.hanzi, c.pinyin, c.german)],
        [for (final c in src) (c.hanzi, c.pinyin, c.german)]);
  });

  test('accepts BOM, CRLF, header-less files and skips bad rows', () {
    final r = parseLectureCsv('﻿一,yī,eins\r\n二,èr\r\n,sān,drei\r\n三,sān,drei\r\n');
    expect([for (final c in r.cards) c.hanzi], ['一', '三']);
    expect(r.skipped, 2);
  });

  test('header row is detected case-insensitively and not imported', () {
    final r = parseLectureCsv('Hanzi, Pinyin ,German\n一,yī,eins\n');
    expect(r.cards.single.german, 'eins');
    expect(r.skipped, 0);
  });

  test('safeFileName', () {
    expect(safeFileName('A/B: C?'), 'A_B_ C_');
    expect(safeFileName('Food and drink'), 'Food and drink');
  });
}
