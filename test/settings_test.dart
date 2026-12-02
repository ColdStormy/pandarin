import 'package:chinese_vocab/screens/settings.dart';
import 'package:chinese_vocab/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

SettingsScreen _screen({
  VoidCallback? onOpenLectures,
  VoidCallback? onImport,
  VoidCallback? onExport,
}) =>
    SettingsScreen(
      onOpenLectures: onOpenLectures ?? () {},
      onImport: onImport ?? () {},
      onExport: onExport ?? () {},
    );

void main() {
  setUpAll(() => AppText.useGoogleFonts = false);

  testWidgets('shows the lectures tile and the placeholder', (t) async {
    await t.pumpWidget(MaterialApp(
        theme: buildTheme(),
        home: _screen()));

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Organize lectures'), findsOneWidget);
    expect(find.text('LECTURES'), findsOneWidget);
    expect(find.text('MORE'), findsOneWidget);
    expect(find.textContaining('More settings will appear'), findsOneWidget);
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
