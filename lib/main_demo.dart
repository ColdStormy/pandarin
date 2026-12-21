import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'db.dart';
import 'lecture_files.dart';
import 'session.dart';

/// Right / wrong answers, cycled over the words. With the default threshold of
/// 80% they show: nothing, 0%, 50%, 80% (red), 90% and 100% (green).
const _results = [(0, 0), (0, 3), (1, 1), (4, 1), (9, 1), (5, 0)];

/// Replaces everything in [db] with the sample lectures and made-up statistics.
/// [lectures] maps CSV file names to their content.
Future<void> seedDemo(AppDb db, Map<String, String> lectures) async {
  // Cascades to cards and statistics.
  await db.delete(db.lectures).go();
  await db.delete(db.settings).go();
  for (final MapEntry(:key, :value) in lectures.entries) {
    await importLectureFile(db, key, value);
  }

  final directions = [
    for (final from in Lang.values)
      for (final to in Lang.values)
        if (from != to) Direction(from, to),
  ];
  for (final (i, card) in (await db.cardsFor(null)).indexed) {
    final (right, wrong) = _results[i % _results.length];
    for (var n = 0; n < right + wrong; n++) {
      await db.recordResult(
          card.id, directions[(i + n) % directions.length], n < right);
    }
  }
}

/// `flutter run -t lib/main_demo.dart`: the app on its own throwaway database.
/// Reads `lectures/` from the working directory, so start it in the project folder.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDb(driftDatabase(name: 'vocab_demo'));
  await seedDemo(db, {
    for (final f in Directory('lectures').listSync().whereType<File>())
      if (f.path.endsWith('.csv'))
        f.uri.pathSegments.last: f.readAsStringSync(),
  });
  runApp(App(db: db, showDebugBanner: true));
}
