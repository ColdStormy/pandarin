import 'package:chinese_vocab/session.dart';
import 'package:chinese_vocab/ui/theme.dart';
import 'package:chinese_vocab/ui/tokens.dart';
import 'package:chinese_vocab/ui/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pump(WidgetTester t, Widget child) => t.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ));

void main() {
  setUpAll(() => AppText.useGoogleFonts = false);

  testWidgets('HanziText is tagged zh-Hans', (t) async {
    await pump(t, const HanziText('你好'));
    expect(t.widget<Text>(find.text('你好')).style?.locale, AppText.zhHans);
  });

  testWidgets('themed buttons are at least 48 high', (t) async {
    await pump(t, FilledButton(onPressed: () {}, child: const Text('Go')));
    expect(t.getSize(find.byType(FilledButton)).height, greaterThanOrEqualTo(48));
  });

  testWidgets('shared widgets build', (t) async {
    final c = TextEditingController(text: 'x');
    await pump(
      t,
      Column(children: [
        const SurfaceCard(child: Text('card')),
        const SectionLabel('Session setup'),
        const EmptyHint('Nothing here'),
        const TitleWithSubtitle('Lecture 1', '6 words'),
        const ResultBadge(right: true),
        const ResultBadge(right: false),
        LabeledField(label: 'German', controller: c),
        LabeledField(label: 'Hanzi', controller: c, hanzi: true),
        CardTable(
          maxHeight: 200,
          rows: const [CardRow('Hallo', 'nǐ hǎo', '你好')],
        ),
        CardTable(
          maxHeight: 200,
          trailingHeader: 'Result',
          rows: const [
            CardRow('Danke', 'xièxie', '谢谢',
                tint: AppColors.errorField, trailing: ResultBadge(right: false)),
          ],
        ),
        const CardTable(rows: [], emptyText: 'No cards yet'),
      ]),
    );
    expect(find.text('SESSION SETUP'), findsOneWidget);
    expect(find.text('你好'), findsOneWidget);
    expect(find.text('RESULT'), findsOneWidget);
    expect(find.text('No cards yet'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsNWidgets(2)); // standalone wrong badge + table row
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('AppDialog: confirm runs callback and closes, cancel closes', (t) async {
    var confirmed = 0;
    await t.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showAppDialog(
              context,
              AppDialog(
                  title: 'Delete?',
                  confirmLabel: 'Delete',
                  destructive: true,
                  onConfirm: () => confirmed++)),
          child: const Text('open'),
        ),
      ),
    ));

    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(find.text('Delete?'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(find.text('Delete?'), findsNothing);
    expect(confirmed, 0);

    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(find.text('Delete?'), findsNothing);
    expect(confirmed, 1);
  });

  test('direction label', () {
    expect(Direction(Lang.hanzi, Lang.german).label, 'Hanzi → German');
  });
}
