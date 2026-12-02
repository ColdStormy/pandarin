import 'package:chinese_vocab/screens/lecture_new.dart';
import 'package:chinese_vocab/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

typedef Saved = (String, List<(String, String, String)>);

/// Pushes the screen from a dummy home route so popping can be observed.
Future<List<Saved>> pumpNew(WidgetTester t) async {
  t.view.physicalSize = const Size(800, 2400); // whole form reachable
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);

  final saved = <Saved>[];
  await t.pumpWidget(MaterialApp(
    theme: buildTheme(),
    home: Builder(
      builder: (context) => TextButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LectureNewScreen(onSave: (name, cards) async {
              saved.add((
                name,
                [for (final c in cards) (c.german, c.pinyin, c.hanzi)],
              ));
              return 1;
            }),
          ),
        ),
        child: const Text('open'),
      ),
    ),
  ));
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
  return saved;
}

// TextField order: name, German, Pinyin, Hanzi.
Future<void> enter(WidgetTester t, int field, String text) =>
    t.enterText(find.byType(TextField).at(field), text);

Future<void> enterCard(WidgetTester t, String de, String py, String hz) async {
  await enter(t, 1, de);
  await enter(t, 2, py);
  await enter(t, 3, hz);
}

String fieldText(WidgetTester t, int field) =>
    t.widget<TextField>(find.byType(TextField).at(field)).controller!.text;

VoidCallback? saveAction(WidgetTester t) =>
    t.widget<TextButton>(find.widgetWithText(TextButton, 'Save')).onPressed;

void main() {
  setUpAll(() => AppText.useGoogleFonts = false);

  testWidgets('Save needs a name', (t) async {
    await pumpNew(t);
    expect(saveAction(t), isNull);
    await enter(t, 0, 'Greetings');
    await t.pump();
    expect(saveAction(t), isNotNull);
    await enter(t, 0, '   ');
    await t.pump();
    expect(saveAction(t), isNull);
  });

  testWidgets('adding a card fills the table and clears the form', (t) async {
    await pumpNew(t);
    expect(find.text('Cards · 0'), findsOneWidget);
    expect(find.textContaining('No cards yet'), findsOneWidget);

    await enterCard(t, 'Hallo', 'nǐ hǎo', '你好');
    await t.tap(find.text('Add card'));
    await t.pump();

    expect(find.text('Cards · 1'), findsOneWidget);
    expect(find.textContaining('No cards yet'), findsNothing);
    expect(find.text('Hallo'), findsOneWidget);
    expect(find.text('你好'), findsOneWidget);
    expect([1, 2, 3].map((i) => fieldText(t, i)), ['', '', '']);
  });

  testWidgets('incomplete card shows an error until typing', (t) async {
    await pumpNew(t);
    const error = 'Fill in German, pinyin and hanzi to add a card.';
    await enter(t, 1, 'Hallo');
    await t.tap(find.text('Add card'));
    await t.pump();
    expect(find.text(error), findsOneWidget);
    expect(find.text('Cards · 0'), findsOneWidget);

    await enter(t, 2, 'nǐ hǎo');
    await t.pump();
    expect(find.text(error), findsNothing);
  });

  testWidgets('Enter on the hanzi field adds the card', (t) async {
    await pumpNew(t);
    await enterCard(t, 'Danke', 'xièxie', '谢谢');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pump();
    expect(find.text('Cards · 1'), findsOneWidget);
  });

  testWidgets('Save passes trimmed values and cards in order, then pops', (t) async {
    final saved = await pumpNew(t);
    await enter(t, 0, '  Greetings ');
    await enterCard(t, 'Hallo', 'nǐ hǎo', '你好');
    await t.tap(find.text('Add card'));
    await t.pump();
    await enterCard(t, 'Danke', 'xièxie', '谢谢');
    await t.tap(find.text('Add card'));
    await t.pump();

    await t.tap(find.text('Save'));
    await t.pumpAndSettle();

    // Records holding a List compare it by identity, so check the parts apart.
    final (name, cards) = saved.single;
    expect(name, 'Greetings');
    expect(cards, [('Hallo', 'nǐ hǎo', '你好'), ('Danke', 'xièxie', '谢谢')]);
    expect(find.text('New lecture'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a lecture without cards can be saved', (t) async {
    final saved = await pumpNew(t);
    await enter(t, 0, 'Empty');
    await t.pump();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    final (name, cards) = saved.single;
    expect(name, 'Empty');
    expect(cards, isEmpty);
  });
}
