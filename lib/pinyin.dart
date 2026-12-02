const _marks = {
  'ā': 'a1', 'á': 'a2', 'ǎ': 'a3', 'à': 'a4',
  'ē': 'e1', 'é': 'e2', 'ě': 'e3', 'è': 'e4',
  'ī': 'i1', 'í': 'i2', 'ǐ': 'i3', 'ì': 'i4',
  'ō': 'o1', 'ó': 'o2', 'ǒ': 'o3', 'ò': 'o4',
  'ū': 'u1', 'ú': 'u2', 'ǔ': 'u3', 'ù': 'u4',
  'ǖ': 'v1', 'ǘ': 'v2', 'ǚ': 'v3', 'ǜ': 'v4',
};

/// Comparable key for pinyin in any notation: toneless letters + tone sequence.
/// `nǐ hǎo`, `ni3hao3` and `Ni3 hao3` all give `nihao|33`. Neutral tone is ignored.
String normalize(String s) {
  s = s.toLowerCase().replaceAll('u:', 'v').replaceAll('ü', 'v');
  final letters = StringBuffer(), tones = StringBuffer();
  for (final c in s.split('')) {
    final m = _marks[c];
    if (m != null) {
      letters.write(m[0]);
      tones.write(m[1]);
    } else if ('1234'.contains(c)) {
      tones.write(c);
    } else if (c.compareTo('a') >= 0 && c.compareTo('z') <= 0) {
      letters.write(c);
    }
  }
  return '$letters|$tones';
}

/// Toneless letters only, used for dictionary search.
String toneless(String s) => normalize(s).split('|').first;

final _byTone = {for (final e in _marks.entries) e.value: e.key};

/// `ni3 hao3` -> `nǐ hǎo`
String numbersToMarks(String s) => s.replaceAllMapped(
      RegExp(r'([a-zA-ZüÜ:]+)([1-5])'),
      (m) {
        var syl = m[1]!.replaceAll('u:', 'ü').replaceAll('v', 'ü');
        final tone = m[2]!;
        if (tone == '5') return syl;
        final lower = syl.toLowerCase();
        int i = lower.indexOf('a');
        if (i < 0) i = lower.indexOf('e');
        if (i < 0) i = lower.indexOf('ou');
        if (i < 0) i = lower.lastIndexOf(RegExp('[iouü]'));
        if (i < 0) return syl;
        final v = lower[i] == 'ü' ? 'v' : lower[i];
        return syl.replaceRange(i, i + 1, _byTone['$v$tone']!);
      },
    );
