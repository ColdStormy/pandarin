import 'dart:collection';

import 'db.dart';

enum Lang { hanzi, pinyin, german }

String field(VocabCard c, Lang l) => switch (l) {
      Lang.hanzi => c.hanzi,
      Lang.pinyin => c.pinyin,
      Lang.german => c.german,
    };

/// One language to exactly one other; the remaining one is the hint.
class Direction {
  final Lang from, to;
  Direction(this.from, this.to) : assert(from != to);

  Lang get hint => Lang.values.firstWhere((l) => l != from && l != to);

  /// Picking the language already on the other side swaps the two.
  Direction withFrom(Lang l) => l == to ? Direction(l, from) : Direction(l, to);
  Direction withTo(Lang l) => l == from ? Direction(to, l) : Direction(from, l);
}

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

/// In-memory learning session. [lectureId] null means all lectures;
/// [deckName] is what the learning and summary screens show for it.
class Session {
  final Direction direction;
  final int? lectureId;
  final String deckName;
  final List<VocabCard> cards;
  final Queue<VocabCard> _queue;
  final Map<int, bool> results = {};

  Session(this.direction, this.lectureId, this.deckName, List<VocabCard> cards,
      {bool shuffle = true})
      : cards = List.unmodifiable(cards),
        _queue = Queue.of(shuffle ? ([...cards]..shuffle()) : cards) {
    if (cards.isEmpty) throw ArgumentError('A session needs at least one card');
  }

  VocabCard? get current => _queue.firstOrNull;
  int get total => cards.length;
  int get done => results.length;
  bool get finished => _queue.isEmpty;
  bool get answered => current != null && results.containsKey(current!.id);

  int get right => results.values.where((r) => r).length;
  int get wrong => results.values.where((r) => !r).length;
  double get accuracy => done == 0 ? 0 : right / done;

  /// True if correct (also after earlier wrong tries); the card stays current until [advance].
  bool submit(String input) {
    final c = current;
    if (c == null || answered) return false;
    final ok = checkAnswer(direction.to, input, field(c, direction.to));
    if (ok) results[c.id] = true;
    return ok;
  }

  /// Gives up on the card: it counts as wrong.
  void reveal() {
    final c = current;
    if (c != null && !answered) results[c.id] = false;
  }

  /// Moves on after the current card was answered or revealed.
  void advance() {
    if (answered) _queue.removeFirst();
  }

  /// Sends an unanswered card to the end of the deck; refused (false) once answered.
  bool skip() {
    if (current == null || answered) return false;
    _queue.addLast(_queue.removeFirst());
    return true;
  }
}
