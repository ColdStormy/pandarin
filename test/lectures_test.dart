import 'package:chinese_vocab/db.dart';
import 'package:chinese_vocab/screens/lectures.dart';
import 'package:chinese_vocab/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

LectureInfo lecture(int id, String name, int cards) => (
      lecture: Lecture(id: id, name: name),
      cardCount: cards,
    );

final items = [
  lecture(1, 'Lecture A', 2),
  lecture(2, 'Lecture B', 1),
  lecture(3, 'Empty', 0),
];

class Harness {
  final opened = <int>[];
  final renamed = <(int, String)>[];
  final deleted = <int>[];
  var newTapped = 0;

  Widget app(List<LectureInfo> data) => MaterialApp(
        theme: buildTheme(),
        home: LecturesScreen(
          lectures: Stream.value(data),
          onRename: (id, name) async => renamed.add((id, name)),
          onDelete: (id) async => deleted.add(id),
          onOpen: (l) => opened.add(l.id),
          onNew: () => newTapped++,
        ),
      );
}

Future<Harness> pumpLectures(WidgetTester t, [List<LectureInfo>? data]) async {
  final h = Harness();
  await t.pumpWidget(h.app(data ?? items));
  await t.pump();
  return h;
}

Future<void> openDialog(WidgetTester t, String tooltip) async {
  await t.tap(find.byTooltip(tooltip));
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() => AppText.useGoogleFonts = false);

  testWidgets('rows show name and word count', (t) async {
    await pumpLectures(t);
    expect(find.text('Lecture A'), findsOneWidget);
    expect(find.text('2 words'), findsOneWidget);
    expect(find.text('1 word'), findsOneWidget);
    expect(find.text('0 words'), findsOneWidget);
  });

  testWidgets('empty list shows the hint', (t) async {
    await pumpLectures(t, []);
    expect(find.textContaining('No lectures yet'), findsOneWidget);
  });

  testWidgets('row opens the lecture, FAB asks for a new one', (t) async {
    final h = await pumpLectures(t);
    await t.tap(find.text('Lecture B'));
    expect(h.opened, [2]);
    await t.tap(find.text('New lecture'));
    expect(h.newTapped, 1);
  });

  testWidgets('rename: prefilled, trims, closes', (t) async {
    final h = await pumpLectures(t);
    await openDialog(t, 'Rename Lecture A');
    expect(find.text('Rename lecture'), findsOneWidget);
    final field = t.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'Lecture A');

    await t.enterText(find.byType(TextField), '  Renamed ');
    await t.pump();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(h.renamed, [(1, 'Renamed')]);
    expect(find.text('Rename lecture'), findsNothing);
  });

  testWidgets('rename: Save is disabled for an empty name', (t) async {
    final h = await pumpLectures(t);
    await openDialog(t, 'Rename Lecture A');
    await t.enterText(find.byType(TextField), '   ');
    await t.pump();
    final save = t.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'));
    expect(save.onPressed, isNull);
    expect(h.renamed, isEmpty);
  });

  testWidgets('rename: Enter saves, Cancel does not', (t) async {
    final h = await pumpLectures(t);
    await openDialog(t, 'Rename Lecture B');
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(h.renamed, isEmpty);
    expect(find.text('Rename lecture'), findsNothing);

    await openDialog(t, 'Rename Lecture B');
    await t.enterText(find.byType(TextField), 'Numbers');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(h.renamed, [(2, 'Numbers')]);
    expect(find.text('Rename lecture'), findsNothing);
  });

  testWidgets('delete: names the words, cancel and confirm', (t) async {
    final h = await pumpLectures(t);
    await openDialog(t, 'Delete Lecture A');
    expect(find.text('Delete “Lecture A”?'), findsOneWidget);
    expect(find.text('This also removes its 2 words. This cannot be undone.'),
        findsOneWidget);

    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(h.deleted, isEmpty);

    await openDialog(t, 'Delete Lecture A');
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(h.deleted, [1]);
    expect(find.text('Delete “Lecture A”?'), findsNothing);
  });

  testWidgets('delete: lecture without words has a short message', (t) async {
    await pumpLectures(t);
    await openDialog(t, 'Delete Empty');
    expect(find.text('This cannot be undone.'), findsOneWidget);
  });
}
