import 'dart:math';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'session.dart';

part 'db.g.dart';

class Lectures extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
}

/// Named `VocabCard` to avoid clashing with Material's `Card` widget.
@DataClassName('VocabCard')
class Cards extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get lectureId =>
      integer().references(Lectures, #id, onDelete: KeyAction.cascade)();
  TextColumn get german => text()();
  TextColumn get pinyin => text()();
  TextColumn get hanzi => text()();
}

/// How often a card was answered right or missed, per direction.
class CardStats extends Table {
  IntColumn get cardId =>
      integer().references(Cards, #id, onDelete: KeyAction.cascade)();
  TextColumn get fromLang => textEnum<Lang>()();
  TextColumn get toLang => textEnum<Lang>()();
  IntColumn get positive => integer().withDefault(const Constant(0))();
  IntColumn get negative => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {cardId, fromLang, toLang};
}

/// Holds at most one row, with id 0.
class Settings extends Table {
  IntColumn get id => integer()();
  IntColumn get memoryThreshold => integer()();
  IntColumn get minAnswers => integer().withDefault(const Constant(3))();

  @override
  Set<Column> get primaryKey => {id};
}

/// A card not yet stored. All three fields are required (trimmed, non-empty).
class CardDraft {
  final String german, pinyin, hanzi;
  CardDraft(String german, String pinyin, String hanzi)
      : german = german.trim(),
        pinyin = pinyin.trim(),
        hanzi = hanzi.trim();

  bool get isValid => german.isNotEmpty && pinyin.isNotEmpty && hanzi.isNotEmpty;

  CardsCompanion toCompanion(int lectureId, {int? id}) {
    if (!isValid) throw ArgumentError('German, pinyin and hanzi are required');
    return CardsCompanion(
      id: id == null ? const Value.absent() : Value(id),
      lectureId: Value(lectureId),
      german: Value(german),
      pinyin: Value(pinyin),
      hanzi: Value(hanzi),
    );
  }
}

typedef LectureInfo = ({Lecture lecture, int cardCount});

@DriftDatabase(tables: [Lectures, Cards, CardStats, Settings])
class AppDb extends _$AppDb {
  AppDb([QueryExecutor? e]) : super(e ?? driftDatabase(name: 'vocab'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // v1 had a flat `words` table; its data is intentionally dropped.
            await m.deleteTable('words');
            await m.createTable(lectures);
            await m.createTable(cards);
          }
          // Only v2 still has the description column; a v1 upgrade created the table without it.
          if (from == 2) await m.dropColumn(lectures, 'description');
          if (from < 4) {
            await m.createTable(cardStats);
            await m.createTable(settings);
          }
          // Older upgrades just created the table with the column.
          if (from == 4) await m.addColumn(settings, settings.minAnswers);
        },
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );

  Stream<List<LectureInfo>> watchLectures() {
    final count = cards.id.count();
    final q = select(lectures).join([
      leftOuterJoin(cards, cards.lectureId.equalsExp(lectures.id)),
    ])
      ..addColumns([count])
      ..groupBy([lectures.id])
      ..orderBy([OrderingTerm.asc(lectures.id)]);
    // Sorted here: SQLite cannot compare numbers inside names.
    return q.watch().map((rows) => [
          for (final r in rows)
            (lecture: r.readTable(lectures), cardCount: r.read(count) ?? 0),
        ]..sort((a, b) => _compareNames(a.lecture.name, b.lecture.name)));
  }

  /// Alphanumerical: ignores case, puts "Lesson 2" before "Lesson 10" and
  /// sorts umlauts with their base letter.
  static int _compareNames(String a, String b) {
    String fold(String s) => s
        .toLowerCase()
        .replaceAll('ä', 'a')
        .replaceAll('ö', 'o')
        .replaceAll('ü', 'u')
        .replaceAll('ß', 'ss');
    return compareNatural(fold(a), fold(b));
  }

  /// Creates the lecture and its cards in one transaction; returns the lecture id.
  Future<int> createLecture(String name, List<CardDraft> drafts) {
    name = _requireName(name);
    return transaction(() async {
      final id = await into(lectures).insert(LecturesCompanion.insert(name: name));
      await _insertCards(id, drafts);
      return id;
    });
  }

  /// Creates the lecture [name], or replaces the cards of the existing one
  /// with that name (keeping its id). Unchanged cards keep their statistics.
  Future<void> importLecture(String name, List<CardDraft> drafts) {
    name = name.trim();
    return transaction(() async {
      final existing = await (select(lectures)
            ..where((l) => l.name.equals(name))
            ..limit(1))
          .getSingleOrNull();
      if (existing == null) {
        await createLecture(name, drafts);
        return;
      }
      // Deleting the cards cascades to their statistics, so read them first.
      final old = await cardsFor(existing.id);
      final stats = await (select(cardStats)
            ..where((s) => s.cardId.isIn([for (final c in old) c.id])))
          .get();
      await (delete(cards)..where((c) => c.lectureId.equals(existing.id))).go();
      await _insertCards(existing.id, drafts);

      final unclaimed = await cardsFor(existing.id);
      for (final o in old) {
        final i = unclaimed.indexWhere((c) =>
            c.german == o.german && c.pinyin == o.pinyin && c.hanzi == o.hanzi);
        if (i < 0) continue;
        final id = unclaimed.removeAt(i).id;
        for (final s in stats.where((s) => s.cardId == o.id)) {
          await into(cardStats).insert(s.copyWith(cardId: id));
        }
      }
    });
  }

  Future<List<Lecture>> lecturesByIds(Set<int> ids) => (select(lectures)
        ..where((l) => l.id.isIn(ids))
        ..orderBy([(l) => OrderingTerm.asc(l.id)]))
      .get();

  Future<void> renameLecture(int id, String name) =>
      (update(lectures)..where((l) => l.id.equals(id)))
          .write(LecturesCompanion(name: Value(_requireName(name))));

  /// Also removes the lecture's cards (cascade).
  Future<void> deleteLecture(int id) =>
      (delete(lectures)..where((l) => l.id.equals(id))).go();

  Stream<List<VocabCard>> watchCards(int lectureId) => _cards(lectureId).watch();

  /// Inserts a new card, or updates the card with [id].
  Future<void> saveCard(int lectureId, CardDraft d, {int? id}) =>
      into(cards).insertOnConflictUpdate(d.toCompanion(lectureId, id: id));

  Future<void> removeCard(int id) =>
      (delete(cards)..where((c) => c.id.equals(id))).go();

  /// Counts one answer for the card in direction [d].
  Future<void> recordResult(int cardId, Direction d, bool correct) {
    final positive = correct ? 1 : 0, negative = correct ? 0 : 1;
    return into(cardStats).insert(
      CardStatsCompanion.insert(
        cardId: cardId,
        fromLang: d.from,
        toLang: d.to,
        positive: Value(positive),
        negative: Value(negative),
      ),
      onConflict: DoUpdate((old) => CardStatsCompanion.custom(
            positive: old.positive + Constant(positive),
            negative: old.negative + Constant(negative),
          )),
    );
  }

  /// Percentage of right answers over all directions, by card id.
  /// Cards that were never practised are absent.
  Stream<Map<int, int>> watchScores(int lectureId) {
    final positive = cardStats.positive.sum();
    final negative = cardStats.negative.sum();
    final q = select(cardStats).join(
        [innerJoin(cards, cards.id.equalsExp(cardStats.cardId))])
      ..where(cards.lectureId.equals(lectureId))
      ..addColumns([positive, negative])
      ..groupBy([cardStats.cardId]);
    return q.watch().map((rows) => {
          for (final r in rows)
            r.read(cardStats.cardId)!:
                (100 * r.read(positive)! / (r.read(positive)! + r.read(negative)!))
                    .round(),
        });
  }

  /// A word's score must be above this to count as memorised.
  Stream<int> watchThreshold() => select(settings)
      .watchSingleOrNull()
      .map((s) => s?.memoryThreshold ?? 80);

  Future<void> setThreshold(int percent) => into(settings).insertOnConflictUpdate(
      SettingsCompanion.insert(
          id: const Value(0), memoryThreshold: percent));

  /// Answers a card needs before it can count as memorised.
  Stream<int> watchMinAnswers() =>
      select(settings).watchSingleOrNull().map((s) => s?.minAnswers ?? 3);

  /// Leaves a stored threshold untouched.
  Future<void> setMinAnswers(int count) => into(settings).insert(
        SettingsCompanion.insert(
            id: const Value(0), memoryThreshold: 80, minAnswers: Value(count)),
        onConflict: DoUpdate((_) => SettingsCompanion(minAnswers: Value(count))),
      );

  /// Cards of one lecture, or of all lectures when [lectureId] is null.
  Future<List<VocabCard>> cardsFor(int? lectureId) => _cards(lectureId).get();

  /// All cards of the lectures, lecture by lecture as they are listed, each in
  /// the order the cards were added.
  Future<List<VocabCard>> browseCards(Set<int> lectureIds) async {
    final listed = await watchLectures().first;
    return [
      for (final l in listed)
        if (lectureIds.contains(l.lecture.id)) ...await cardsFor(l.lecture.id),
    ];
  }

  /// Draws up to [count] cards of the lectures (all when [lectureIds] is null)
  /// by chance: the lower the success rate in direction [d], the likelier.
  /// With [memory], memorised cards only fill the places the others leave.
  Future<List<VocabCard>> pickCards(
    Set<int>? lectureIds,
    Direction d,
    int count, {
    required bool memory,
    Random? random,
  }) async {
    final rng = random ?? Random();
    final all = [
      for (final c in await cardsFor(null))
        if (lectureIds?.contains(c.lectureId) ?? true) c,
    ];
    final threshold = await watchThreshold().first;
    final minAnswers = await watchMinAnswers().first;
    final rows = await (select(cardStats)
          ..where((s) =>
              s.fromLang.equalsValue(d.from) & s.toLang.equalsValue(d.to)))
        .get();
    final stats = {for (final s in rows) s.cardId: s};

    // Smallest keys win: a weighted draw without replacement.
    (int, double) key(VocabCard c) {
      final s = stats[c.id];
      final answers = s == null ? 0 : s.positive + s.negative;
      final score = answers == 0 ? 0 : (100 * s!.positive / answers).round();
      final known = memory && answers >= minAnswers && score > threshold;
      // 110 - score: even a card that is always right keeps a chance.
      return (known ? 1 : 0, -log(1 - rng.nextDouble()) / (110 - score));
    }

    final keyed = [for (final c in all) (key(c), c)]
      ..sort((a, b) {
        final group = a.$1.$1.compareTo(b.$1.$1);
        return group != 0 ? group : a.$1.$2.compareTo(b.$1.$2);
      });
    return [for (final (_, c) in keyed.take(count)) c];
  }

  SimpleSelectStatement<$CardsTable, VocabCard> _cards(int? lectureId) =>
      select(cards)
        ..where((c) =>
            lectureId == null ? const Constant(true) : c.lectureId.equals(lectureId))
        ..orderBy([(c) => OrderingTerm.asc(c.id)]);

  Future<void> _insertCards(int lectureId, List<CardDraft> drafts) => batch((b) =>
      b.insertAll(cards, [for (final d in drafts) d.toCompanion(lectureId)]));

  static String _requireName(String name) {
    name = name.trim();
    if (name.isEmpty) throw ArgumentError('Lecture name is required');
    return name;
  }
}
