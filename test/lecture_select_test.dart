import 'package:pandarin/db.dart';
import 'package:pandarin/screens/lecture_select.dart';
import 'package:pandarin/session.dart';
import 'package:pandarin/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

LectureInfo lecture(int id, String name) =>
    (lecture: Lecture(id: id, name: name), cardCount: 3);

/// Opens the screen; the returned list receives what it pops.
Future<List<DeckSelection?>> open(WidgetTester t, DeckSelection initial) async {
  t.view.physicalSize = const Size(780, 1688); // 390 x 844 logical
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final popped = <DeckSelection?>[];
  await t.pumpWidget(MaterialApp(
    theme: buildTheme(),
    home: Builder(
      builder: (context) => TextButton(
        onPressed: () async => popped.add(await Navigator.push<DeckSelection>(
          context,
          MaterialPageRoute(
            builder: (_) => LectureSelectScreen(
              lectures: Stream.value([lecture(1, 'A'), lecture(2, 'B')]),
              initial: initial,
            ),
          ),
        )),
        child: const Text('open'),
      ),
    ),
  ));
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
  return popped;
}

List<bool?> checks(WidgetTester t) => [
      for (final c in t.widgetList<CheckboxListTile>(
          find.byType(CheckboxListTile)))
        c.value
    ];

bool doneEnabled(WidgetTester t) =>
    t.widget<FilledButton>(find.byType(FilledButton)).onPressed != null;

void main() {
  setUpAll(() => AppText.useGoogleFonts = false);

  testWidgets('shows the current selection and returns the new one', (t) async {
    final popped = await open(t, (lectureIds: {2}, count: 20));
    expect(checks(t), [false, true]);
    expect(find.text('20'), findsOneWidget);

    await t.tap(find.text('A'));
    await t.enterText(find.byType(TextField), '7');
    await t.pump();
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    expect(popped.single, (lectureIds: null, count: 7)); // both = all
  });

  testWidgets('clear, select all and validation', (t) async {
    final popped = await open(t, (lectureIds: null, count: 20));
    await t.tap(find.text('Clear'));
    await t.pump();
    expect(checks(t), [false, false]);
    expect(doneEnabled(t), isFalse);

    await t.tap(find.text('Select all'));
    await t.pump();
    expect(checks(t), [true, true]);
    for (final bad in ['', '0']) {
      await t.enterText(find.byType(TextField), bad);
      await t.pump();
      expect(doneEnabled(t), isFalse, reason: bad);
    }

    await t.pageBack();
    await t.pumpAndSettle();
    expect(popped, [null]);
  });
}
