import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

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

@DriftDatabase(tables: [Lectures, Cards])
class AppDb extends _$AppDb {
  AppDb([QueryExecutor? e]) : super(e ?? driftDatabase(name: 'vocab'));

  @override
  int get schemaVersion => 3;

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
    return q.watch().map((rows) => [
          for (final r in rows)
            (lecture: r.readTable(lectures), cardCount: r.read(count) ?? 0),
        ]);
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
  /// with that name (keeping its id).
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
      await (delete(cards)..where((c) => c.lectureId.equals(existing.id))).go();
      await _insertCards(existing.id, drafts);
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

  /// Cards of one lecture, or of all lectures when [lectureId] is null.
  Future<List<VocabCard>> cardsFor(int? lectureId) => _cards(lectureId).get();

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
