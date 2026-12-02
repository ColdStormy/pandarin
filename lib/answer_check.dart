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

/// Lowercase, no `(notes)`, no spaces/apostrophes/basic punctuation, no diacritics.
String _fold(String s) {
  final b = StringBuffer();
  for (final c in s
      .replaceAll(RegExp(r'\([^)]*\)'), '')
      .toLowerCase()
      .replaceAll(RegExp(r"[\s'’\-.,!?，。！？]"), '')
      .split('')) {
    b.write(_plain[c] ?? c);
  }
  return b.toString();
}

/// Hanzi: exact. Pinyin/German: ignores case, spaces, punctuation and diacritics.
/// German also accepts any `/` or `;` separated alternative and ignores `(notes)`.
bool checkAnswer(Lang to, String input, String expected) {
  if (input.trim().isEmpty) return false;
  if (to == Lang.hanzi) return input.trim() == expected.trim();
  final a = _fold(input);
  if (a.isEmpty) return false;
  final options = to == Lang.german ? expected.split(RegExp('[/;]')) : [expected];
  return options.any((e) => _fold(e) == a);
}
