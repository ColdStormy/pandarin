import 'package:pandarin/db.dart';
import 'package:pandarin/session.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<String>> lectureColumns(AppDb db) async {
  final rows = await db.customSelect('PRAGMA table_info(lectures)').get();
  return [for (final r in rows) r.read<String>('name')];
}

void main() {
  test('v2 upgrade drops the description and keeps lectures and cards', () async {
    final db = AppDb(NativeDatabase.memory(setup: (raw) {
      raw.execute('CREATE TABLE lectures (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
          "name TEXT NOT NULL, description TEXT NOT NULL DEFAULT '')");
      raw.execute('CREATE TABLE cards (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
          'lecture_id INTEGER NOT NULL REFERENCES lectures (id) ON DELETE CASCADE, '
          'german TEXT NOT NULL, pinyin TEXT NOT NULL, hanzi TEXT NOT NULL)');
      raw.execute("INSERT INTO lectures (name, description) VALUES ('Greetings', 'old')");
      raw.execute("INSERT INTO cards (lecture_id, german, pinyin, hanzi) "
          "VALUES (1, 'Hallo', 'nǐ hǎo', '你好')");
      raw.execute('PRAGMA user_version = 2');
    }));
    addTearDown(db.close);

    final infos = await db.watchLectures().first;
    expect(infos.single.lecture.name, 'Greetings');
    expect(infos.single.cardCount, 1);
    expect(await lectureColumns(db), ['id', 'name']);

    await db.recordResult(1, Direction(Lang.hanzi, Lang.german), true);
    expect(await db.watchScores(1).first, {1: 100});
    expect(await db.watchThreshold().first, 80);
  });

  test('v4 upgrade adds the minimum answers and keeps the threshold', () async {
    final db = AppDb(NativeDatabase.memory(setup: (raw) {
      raw.execute('CREATE TABLE settings (id INTEGER NOT NULL, '
          'memory_threshold INTEGER NOT NULL, PRIMARY KEY (id))');
      raw.execute('INSERT INTO settings VALUES (0, 60)');
      raw.execute('PRAGMA user_version = 4');
    }));
    addTearDown(db.close);

    expect(await db.watchThreshold().first, 60);
    expect(await db.watchMinAnswers().first, 3);
  });

  test('v1 upgrade creates lectures without the description', () async {
    final db = AppDb(NativeDatabase.memory(setup: (raw) {
      raw.execute('PRAGMA user_version = 1');
    }));
    addTearDown(db.close);

    expect(await db.watchLectures().first, isEmpty);
    expect(await lectureColumns(db), ['id', 'name']);
  });
}
