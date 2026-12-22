import 'package:pandarin/db.dart';
import 'package:pandarin/screens/lecture_words.dart';
import 'package:pandarin/ui/theme.dart';
import 'package:pandarin/ui/tokens.dart';
import 'package:pandarin/ui/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

VocabCard card(int id, String de, String py, String hz) =>
    VocabCard(id: id, lectureId: 1, german: de, pinyin: py, hanzi: hz);

final cards = [
  card(1, 'Hallo', 'nǐ hǎo', '你好'),
  card(2, 'Danke', 'xièxie', '谢谢'),
];

typedef Saved = (String, String, String, int?);

class Harness {
  final saved = <Saved>[];
  final removed = <int>[];

  Widget app(List<VocabCard> data, Map<int, int> scores) => MaterialApp(
        theme: buildTheme(),
        home: LectureWordsScreen(
          lecture: Lecture(id: 1, name: 'Greetings'),
          cards: Stream.value(data),
          scores: Stream.value(scores),
          threshold: Stream.value(80),
          onSave: (d, {id}) async => saved.add((d.german, d.pinyin, d.hanzi, id)),
          onRemove: (id) async => removed.add(id),
        ),
      );
}

Future<Harness> pumpWords(WidgetTester t,
    [List<VocabCard>? data, Map<int, int> scores = const {}]) async {
  final h = Harness();
  await t.pumpWidget(h.app(data ?? cards, scores));
  await t.pump();
  return h;
}

// Only the dialog has text fields: German, Pinyin, Hanzi.
Future<void> enter(WidgetTester t, int field, String text) =>
    t.enterText(find.byType(TextField).at(field), text);

String fieldText(WidgetTester t, int field) =>
    t.widget<TextField>(find.byType(TextField).at(field)).controller!.text;

VoidCallback? confirmAction(WidgetTester t, String label) =>
    t.widget<FilledButton>(find.widgetWithText(FilledButton, label)).onPressed;

void main() {
  setUpAll(() => AppText.useGoogleFonts = false);

  testWidgets('header and rows', (t) async {
    await pumpWords(t);
    expect(find.text('Greetings'), findsOneWidget);
    expect(find.text('2 words · Tap a word to edit'), findsOneWidget);
    for (final s in ['你好', 'nǐ hǎo', 'Hallo', '谢谢', 'xièxie', 'Danke']) {
      expect(find.text(s), findsOneWidget);
    }
  });

  testWidgets('score is green only above the threshold', (t) async {
    Color? color(String s) => t.widget<Text>(find.text(s)).style?.color;

    await pumpWords(t, cards, {1: 81, 2: 80});
    expect(color('81%'), AppColors.successText);
    expect(color('80%'), AppColors.errorText);
  });

  testWidgets('unpractised words show no score', (t) async {
    await pumpWords(t);
    expect(find.textContaining('%'), findsNothing);
  });

  testWidgets('singular count and empty state', (t) async {
    await pumpWords(t, [cards.first]);
    expect(find.text('1 word · Tap a word to edit'), findsOneWidget);

    await pumpWords(t, []);
    expect(find.text('No words in this lecture yet.'), findsOneWidget);
    expect(find.text('0 words · Tap a word to edit'), findsOneWidget);
  });

  testWidgets('edit: prefilled, trims, keeps the id', (t) async {
    final h = await pumpWords(t);
    await t.tap(find.text('Danke'));
    await t.pumpAndSettle();
    expect(find.text('Edit word'), findsOneWidget);
    expect([0, 1, 2].map((i) => fieldText(t, i)), ['Danke', 'xièxie', '谢谢']);

    await enter(t, 0, '  Vielen Dank ');
    await t.pump();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();

    expect(h.saved, [('Vielen Dank', 'xièxie', '谢谢', 2)]);
    expect(find.text('Edit word'), findsNothing);
  });

  testWidgets('edit: Save needs all fields, Cancel saves nothing', (t) async {
    final h = await pumpWords(t);
    await t.tap(find.text('Hallo'));
    await t.pumpAndSettle();
    expect(confirmAction(t, 'Save'), isNotNull);

    await enter(t, 2, '   ');
    await t.pump();
    expect(confirmAction(t, 'Save'), isNull);

    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(h.saved, isEmpty);
    expect(find.byType(AppDialog), findsNothing);
  });

  testWidgets('add: disabled until complete, then saves with no id', (t) async {
    final h = await pumpWords(t);
    await t.tap(find.text('Add word')); // the FAB
    await t.pumpAndSettle();
    expect(find.byType(AppDialog), findsOneWidget);
    expect(confirmAction(t, 'Add'), isNull);

    await enter(t, 0, 'Tschüss');
    await enter(t, 1, 'zàijiàn');
    await t.pump();
    expect(confirmAction(t, 'Add'), isNull);

    await enter(t, 2, '再见');
    await t.pump();
    expect(confirmAction(t, 'Add'), isNotNull);
    await t.tap(find.text('Add'));
    await t.pumpAndSettle();

    expect(h.saved, [('Tschüss', 'zàijiàn', '再见', null)]);
    expect(find.byType(AppDialog), findsNothing);
  });

  testWidgets('add: Enter on hanzi saves when valid', (t) async {
    final h = await pumpWords(t);
    await t.tap(find.text('Add word'));
    await t.pumpAndSettle();
    await enter(t, 0, 'Bitte');
    await enter(t, 1, 'qǐng');
    await enter(t, 2, '请');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(h.saved, [('Bitte', 'qǐng', '请', null)]);
    expect(find.byType(AppDialog), findsNothing);
  });

  testWidgets('delete from the editor asks first', (t) async {
    final h = await pumpWords(t);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    await t.tap(find.text('Danke'));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete word'));
    await t.pumpAndSettle();
    expect(find.text('Delete “Danke”?'), findsOneWidget);
    await t.tap(find.text('Cancel').last);
    await t.pumpAndSettle();
    expect(h.removed, isEmpty);
    expect(find.text('Edit word'), findsOneWidget);

    await t.tap(find.text('Delete word'));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(h.removed, [2]);
    expect(find.byType(AppDialog), findsNothing);
  });

  testWidgets('a new word has no delete button', (t) async {
    await pumpWords(t);
    await t.tap(find.text('Add word'));
    await t.pumpAndSettle();
    expect(find.text('Delete word'), findsNothing);
  });

  testWidgets('holding selects several words, Delete removes them', (t) async {
    final h = await pumpWords(t);
    await t.longPress(find.text('Hallo'));
    await t.pumpAndSettle();
    await t.tap(find.text('Danke'));
    await t.pumpAndSettle();
    expect(find.text('2 selected'), findsOneWidget);
    expect(find.byType(AppDialog), findsNothing);

    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(find.text('Delete 2 words?'), findsOneWidget);
    await t.tap(find.text('Delete').last);
    await t.pumpAndSettle();
    expect(h.removed, [1, 2]);
    expect(find.text('Add word'), findsOneWidget);
  });
}
