import 'package:csv/csv.dart';

import 'db.dart';

/// One lecture per CSV file: header `hanzi,pinyin,german`, one card per row.
/// The lecture name is the file name, so it is not part of the content.
const csvHeader = ['hanzi', 'pinyin', 'german'];

// No delimiter auto-detection: German text may contain ';' or tabs.
final _csv = Csv(autoDetect: false, lineDelimiter: '\n');

String lectureToCsv(List<VocabCard> cards) => _csv.encode([
      csvHeader,
      for (final c in cards) [c.hanzi, c.pinyin, c.german],
    ]);

/// Rows that are not three non-empty fields are counted in `skipped`.
({List<CardDraft> cards, int skipped}) parseLectureCsv(String text) {
  if (text.startsWith('﻿')) text = text.substring(1);
  final rows = _csv.decode(text).map((r) => [for (final f in r) '$f']).toList();
  if (rows.isNotEmpty &&
      rows.first.map((f) => f.trim().toLowerCase()).join(',') ==
          csvHeader.join(',')) {
    rows.removeAt(0);
  }
  final cards = <CardDraft>[];
  for (final r in rows) {
    if (r.length != 3) continue;
    final d = CardDraft(r[2], r[1], r[0]);
    if (d.isValid) cards.add(d);
  }
  return (cards: cards, skipped: rows.length - cards.length);
}

/// Lecture name -> a file name that is valid on Linux, Android and Windows.
String safeFileName(String lectureName) =>
    lectureName.replaceAll(RegExp(r'[/\\:*?"<>|]'), '_').trim();
