import 'dart:io';

import 'package:pandarin/db.dart';
import 'package:pandarin/main_demo.dart';
import 'package:pandarin/session.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('seeds the sample lectures with every kind of score, repeatably', () async {
    final db = AppDb(NativeDatabase.memory());
    addTearDown(db.close);
    final files = {
      for (final f in Directory('lectures').listSync().whereType<File>())
        f.uri.pathSegments.last: f.readAsStringSync(),
    };

    Future<List<(String, int, List<int>)>> snapshot() async => [
          for (final l in await db.watchLectures().first)
            (
              l.lecture.name,
              l.cardCount,
              (await db.watchScores(l.lecture.id).first).values.toList(),
            ),
        ];

    await seedDemo(db, files);
    final first = await snapshot();
    expect(first.length, 4);
    expect({for (final l in first) ...l.$3}, {0, 50, 80, 90, 100});

    // Memory has an effect: some cards are memorised, so they come last.
    final dir = Direction(Lang.hanzi, Lang.german);
    final all = await db.cardsFor(null);
    final picked = await db.pickCards(null, dir, 20, memory: true);
    expect(picked, hasLength(20));
    expect(all.length, greaterThan(20));

    await db.setThreshold(10);
    await seedDemo(db, files);
    expect('${await snapshot()}', '$first');
    expect(await db.watchThreshold().first, 80);
  });
}
