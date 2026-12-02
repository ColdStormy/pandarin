import 'dart:convert';
import 'dart:io' show gzip;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'pinyin.dart';

class DictEntry {
  final String trad, simp, pinyin;
  final List<String> defs;
  late final py = toneless(pinyin);
  late final lowerDefs = [
    for (final d in defs) d.replaceAll(RegExp(r'\([^)]*\)|[.!?]'), '').trim().toLowerCase()
  ];
  DictEntry(this.trad, this.simp, this.pinyin, this.defs);
}

final _line = RegExp(r'^(\S+) (\S+) \[([^\]]*)\] /(.*)/\s*$');

List<DictEntry> parseCedict(String text) => [
      for (final l in text.split('\n'))
        if (_line.firstMatch(l) case final m?)
          DictEntry(m[1]!, m[2]!, m[3]!, m[4]!.split('/')),
    ];

/// HanDeDict, loaded lazily from assets on first use.
class Dictionary {
  static Future<List<DictEntry>>? _entries;

  static Future<List<DictEntry>> get entries => _entries ??= rootBundle
      .load('assets/handedict.u8.gz')
      .then((b) => compute(_decodeUtf8, b.buffer.asUint8List()));

  static Future<List<DictEntry>> lookup(String q) async =>
      search(await entries, q);
}

List<DictEntry> _decodeUtf8(Uint8List gz) =>
    parseCedict(utf8.decode(gzip.decode(gz)));

/// Matches Han characters, pinyin (tones ignored) or German substring.
List<DictEntry> search(List<DictEntry> all, String q, {int limit = 30}) {
  q = q.trim();
  if (q.isEmpty) return [];
  final isHan = RegExp(r'[㐀-鿿]').hasMatch(q);
  final py = toneless(q), lq = q.toLowerCase();
  final hits = <(int, DictEntry)>[];
  for (final e in all) {
    int? rank;
    if (isHan) {
      if (e.simp == q || e.trad == q) {
        rank = 0;
      } else if (e.simp.contains(q) || e.trad.contains(q)) {
        rank = 2;
      }
    } else {
      if (e.py == py || e.lowerDefs.contains(lq)) {
        rank = 0;
      } else if (e.lowerDefs.any((d) => d.startsWith(lq))) {
        rank = 1;
      } else if (e.lowerDefs.any((d) => d.contains(lq))) {
        rank = 3;
      }
    }
    if (rank != null) hits.add((rank, e));
  }
  hits.sort((a, b) => a.$1 != b.$1
      ? a.$1 - b.$1
      : a.$2.simp.length - b.$2.simp.length);
  return [for (final h in hits.take(limit)) h.$2];
}
