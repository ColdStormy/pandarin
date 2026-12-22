import 'package:pandarin/screens/settings.dart';
import 'package:pandarin/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

SettingsScreen _screen({
  VoidCallback? onOpenLectures,
  VoidCallback? onImport,
  VoidCallback? onExport,
  ValueChanged<int>? onThreshold,
  ValueChanged<int>? onMinAnswers,
}) =>
    SettingsScreen(
      onOpenLectures: onOpenLectures ?? () {},
      onImport: onImport ?? () {},
      onExport: onExport ?? () {},
      threshold: Stream.value(80),
      onThreshold: onThreshold ?? (_) {},
      minAnswers: Stream.value(3),
      onMinAnswers: onMinAnswers ?? (_) {},
      version: Future.value('1.2.3'),
    );

void main() {
  setUpAll(() => AppText.useGoogleFonts = false);

  testWidgets('shows the lectures tile and the threshold', (t) async {
    await t.pumpWidget(MaterialApp(
        theme: buildTheme(),
        home: _screen()));
    await t.pump();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Organize lectures'), findsOneWidget);
    expect(find.text('LECTURES'), findsOneWidget);
    expect(find.text('LEARNING'), findsOneWidget);
    expect(find.text('Memory threshold'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
  });

  testWidgets('shows the version at the bottom', (t) async {
    await t.pumpWidget(MaterialApp(theme: buildTheme(), home: _screen()));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Pandarin Version 1.2.3'), 200);
    expect(find.text('Pandarin Version 1.2.3'), findsOneWidget);
  });

  testWidgets('tapping the tile calls onOpenLectures', (t) async {
    var opened = 0;
    await t.pumpWidget(MaterialApp(
        theme: buildTheme(),
        home: _screen(onOpenLectures: () => opened++)));

    await t.tap(find.text('Organize lectures'));
    expect(opened, 1);
  });

  testWidgets('import and export tiles call their callbacks', (t) async {
    var imports = 0, exports = 0;
    await t.pumpWidget(MaterialApp(
        theme: buildTheme(),
        home: _screen(onImport: () => imports++, onExport: () => exports++)));

    await t.tap(find.text('Import lectures'));
    await t.tap(find.text('Export lectures'));
    expect((imports, exports), (1, 1));
  });

  testWidgets('moving the slider reports the new threshold', (t) async {
    final picked = <int>[];
    await t.pumpWidget(MaterialApp(
        theme: buildTheme(), home: _screen(onThreshold: picked.add)));
    await t.pump();

    await t.drag(find.byType(Slider).first, const Offset(-1000, 0));
    expect(picked.last, 0);
  });

  testWidgets('the second slider sets the minimum answers', (t) async {
    t.view.physicalSize = const Size(780, 2400); // tall enough for the whole list
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final picked = <int>[];
    await t.pumpWidget(MaterialApp(
        theme: buildTheme(), home: _screen(onMinAnswers: picked.add)));
    await t.pumpAndSettle();
    expect(find.text('Minimum answers'), findsOneWidget);

    await t.drag(find.byType(Slider).last, const Offset(-1000, 0));
    expect(picked.last, 1);
  });

  testWidgets('back button is a chevron and pops', (t) async {
    await t.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => _screen())),
          child: const Text('open'),
        ),
      ),
    ));

    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left), findsOneWidget);

    await t.tap(find.byTooltip('Back'));
    await t.pumpAndSettle();
    expect(find.text('Settings'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });
}
