import 'package:pandarin/db.dart';
import 'package:pandarin/screens/browse_setup.dart';
import 'package:pandarin/session.dart';
import 'package:pandarin/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

LectureInfo lecture(int id, String name, [int cards = 3]) =>
    (lecture: Lecture(id: id, name: name), cardCount: cards);

final started = <(Set<int>, String)>[];

Future<void> pump(WidgetTester t, BrowseChoice choice,
    [List<LectureInfo>? lectures]) async {
  t.view.physicalSize = const Size(780, 1688); // 390 x 844 logical
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    key: UniqueKey(), // a fresh screen on every call
    theme: buildTheme(),
    home: BrowseSetupScreen(
      lectures: Stream.value(lectures ?? [lecture(1, 'A'), lecture(2, 'B')]),
      choice: choice,
      onStart: (ids, name) => started.add((ids, name)),
    ),
  ));
  await t.pump();
}

List<bool?> checks(WidgetTester t) => [
      for (final c in t.widgetList<CheckboxListTile>(
          find.byType(CheckboxListTile)))
        c.value
    ];

bool startEnabled(WidgetTester t) =>
    t.widget<FilledButton>(find.byType(FilledButton)).onPressed != null;

Future<void> tap(WidgetTester t, String text) async {
  await t.tap(find.text(text));
  await t.pump();
}

void main() {
  setUpAll(() => AppText.useGoogleFonts = false);
  setUp(started.clear);

  testWidgets('nothing is ticked at first; ticking enables start', (t) async {
    final choice = BrowseChoice();
    await pump(t, choice);
    expect(checks(t), [false, false]);
    expect(startEnabled(t), isFalse);
    expect(choice.germanFront, isFalse);

    await tap(t, 'B');
    await tap(t, 'German');
    await tap(t, 'Start');
    expect(started.single.$1, {2});
    expect(started.single.$2, 'B');
    expect(choice.germanFront, isTrue);
  });

  testWidgets('select all and clear', (t) async {
    await pump(t, BrowseChoice());
    await tap(t, 'Select all');
    expect(checks(t), [true, true]);
    await tap(t, 'Start');
    expect(started.single.$2, 'All lectures');
    await tap(t, 'Clear');
    expect(checks(t), [false, false]);
    expect(startEnabled(t), isFalse);
  });

  testWidgets('only empty lectures cannot be started', (t) async {
    await pump(t, BrowseChoice(), [lecture(1, 'Empty', 0), lecture(2, 'B')]);
    await tap(t, 'Empty');
    expect(startEnabled(t), isFalse);
  });

  testWidgets('the choice is still there when opened again', (t) async {
    final choice = BrowseChoice();
    await pump(t, choice);
    await tap(t, 'A');
    await tap(t, 'German');
    await pump(t, choice);
    expect(checks(t), [true, false]);
    expect(choice.germanFront, isTrue);
  });
}
