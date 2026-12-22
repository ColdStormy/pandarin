import 'session.dart';

const _plain = {
  'ā': 'a', 'á': 'a', 'ǎ': 'a', 'à': 'a', 'ä': 'a',
  'ē': 'e', 'é': 'e', 'ě': 'e', 'è': 'e',
  'ī': 'i', 'í': 'i', 'ǐ': 'i', 'ì': 'i',
  'ō': 'o', 'ó': 'o', 'ǒ': 'o', 'ò': 'o', 'ö': 'o',
  'ū': 'u', 'ú': 'u', 'ǔ': 'u', 'ù': 'u',
  'ǖ': 'u', 'ǘ': 'u', 'ǚ': 'u', 'ǜ': 'u', 'ü': 'u',
  'ß': 'ss',
};

/// Between alternative translations, including the full-width Chinese forms.
final _separators = RegExp('[/;,／；，、]');

final _notes = RegExp(r'\([^)]*\)|（[^）]*）');

/// Lowercase, no spaces/apostrophes/basic punctuation, no diacritics.
String _fold(String s) {
  final b = StringBuffer();
  for (final c in s
      .toLowerCase()
      .replaceAll(RegExp(r"[\s'’\-.,!?，。！？]"), '')
      .split('')) {
    b.write(_plain[c] ?? c);
  }
  return b.toString();
}

/// Accepts the whole of [expected] or any one of its alternatives, separated by
/// slashes, semicolons or commas; `(notes)` are optional.
/// Hanzi must match exactly, Pinyin and German ignore case, spaces, punctuation
/// and diacritics.
bool checkAnswer(Lang to, String input, String expected) {
  final normalise = to == Lang.hanzi ? (String s) => s.trim() : _fold;
  String plain(String s) => normalise(s.replaceAll(_notes, ''));
  final a = plain(input);
  if (a.isEmpty) return false;
  // Notes go first, so a separator inside one does not split it.
  final alternatives = expected.replaceAll(_notes, '').split(_separators);
  return normalise(input) == normalise(expected) ||
      [expected, ...alternatives].any((e) => plain(e) == a);
}
