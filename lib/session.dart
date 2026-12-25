import 'dart:collection';

import 'answer_check.dart';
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

/// What a session draws from: [lectureIds] null means all lectures;
/// [count] is the number of cards to ask.
typedef DeckSelection = ({Set<int>? lectureIds, int count});

/// What card browsing shows: the ticked lectures, and whether the front is the
/// translation instead of hanzi and pinyin. Kept until the app is closed.
class BrowseChoice {
  Set<int> lectureIds = {};
  bool germanFront = false;
}

/// In-memory learning session.
/// [deckName] is what the learning and summary screens show for it.
class Session {
  final Direction direction;
  final String deckName;
  final List<VocabCard> cards;
  final Queue<VocabCard> _queue;
  final Map<int, bool> results = {};

  Session(this.direction, this.deckName, List<VocabCard> cards,
      {bool shuffle = true})
      : cards = List.unmodifiable(cards),
        _queue = Queue.of(shuffle ? ([...cards]..shuffle()) : cards) {
    if (cards.isEmpty) throw ArgumentError('A session needs at least one card');
  }

  VocabCard? get current => _queue.firstOrNull;
  int get total => cards.length;
  int get done => results.length;
  int get remaining => total - done;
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
