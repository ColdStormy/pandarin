import 'package:pandarin/db.dart';
import 'package:pandarin/lecture_files.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDb db;
  setUp(() => db = AppDb(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('importLectureFile names the lecture after the file and counts skipped rows',
      () async {
    final skipped = await importLectureFile(
        db, 'Food.CSV', 'hanzi,pinyin,german\n饭,fàn,Reis\n,sān,drei\n茶,chá,Tee\n');
    expect(skipped, 1);
    final l = (await db.watchLectures().first).single;
    expect((l.lecture.name, l.cardCount), ('Food', 2));
  });

  test('importLectureFile rejects a file without valid rows', () async {
    expect(() => importLectureFile(db, 'Empty.csv', 'hanzi,pinyin,german\n'),
        throwsFormatException);
  });

  test('lecturesByIds returns only the chosen lectures in id order', () async {
    final a = await db.createLecture('A', []);
    await db.createLecture('B', []);
    final c = await db.createLecture('C', []);
    expect([for (final l in await db.lecturesByIds({c, a})) l.name], ['A', 'C']);
  });
}
