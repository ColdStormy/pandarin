import 'package:chinese_vocab/db.dart';
import 'package:chinese_vocab/screens/lectures_export.dart';
import 'package:chinese_vocab/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

LectureInfo info(int id, String name, int n) =>
    (lecture: Lecture(id: id, name: name), cardCount: n);

void main() {
  setUpAll(() => AppText.useGoogleFonts = false);

  testWidgets('select lectures and export their ids', (t) async {
    Set<int>? exported;
    await t.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: LecturesExportScreen(
        lectures: Stream.value([info(1, 'Greetings', 12), info(2, 'Numbers', 1)]),
        onExport: (ids) async {
          exported = ids;
          return false;
        },
      ),
    ));
    await t.pump();

    FilledButton button() => t.widget<FilledButton>(find.byType(FilledButton));
    expect(button().onPressed, isNull);

    await t.tap(find.text('Numbers'));
    await t.pump();
    expect(find.text('Export 1 lecture'), findsOneWidget);
    await t.tap(find.byType(FilledButton));
    await t.pump();
    expect(exported, {2});

    await t.tap(find.text('Select all'));
    await t.pump();
    expect(find.text('Export 2 lectures'), findsOneWidget);
    await t.tap(find.text('Clear'));
    await t.pump();
    expect(button().onPressed, isNull);
  });

  testWidgets('shows a hint when there are no lectures', (t) async {
    await t.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: LecturesExportScreen(
          lectures: Stream.value(const []), onExport: (_) async => false),
    ));
    await t.pump();
    expect(find.text('No lectures to export yet.'), findsOneWidget);
  });
}
