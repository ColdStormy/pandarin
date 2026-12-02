import 'package:pandarin/db.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDb d;
  setUp(() => d = AppDb(NativeDatabase.memory()));
  tearDown(() => d.close());

  test('lectures, counts, cascade, cardsFor', () async {
    final a = await d.createLecture(' Greetings ', [
      CardDraft('Hallo', 'nǐ hǎo', '你好'),
      CardDraft('Danke', 'xièxie', '谢谢'),
    ]);
    final b = await d.createLecture('Empty', []);

    var l = await d.watchLectures().first;
    expect([for (final x in l) (x.lecture.name, x.cardCount)],
        [('Greetings', 2), ('Empty', 0)]);

    await d.renameLecture(b, 'Numbers');
    await d.saveCard(b, CardDraft('eins', 'yī', '一'));
    expect((await d.cardsFor(null)).length, 3);
    expect((await d.cardsFor(b)).single.hanzi, '一');

    final first = (await d.watchCards(a).first).first;
    await d.saveCard(a, CardDraft('Hi', 'nǐ hǎo', '你好'), id: first.id);
    expect((await d.watchCards(a).first).first.german, 'Hi');

    await d.removeCard(first.id);
    expect((await d.watchCards(a).first).length, 1);

    await d.deleteLecture(a);
    expect((await d.cardsFor(null)).single.hanzi, '一'); // a's cards cascaded
    l = await d.watchLectures().first;
    expect([for (final x in l) (x.lecture.name, x.cardCount)], [('Numbers', 1)]);
  });

  test('importLecture creates, then replaces cards of the same name', () async {
    await d.importLecture(' L ', [CardDraft('eins', 'yī', '一')]);
    final id = (await d.watchLectures().first).single.lecture.id;
    await d.renameLecture(id, 'L'); // trimmed name matches on re-import

    await d.importLecture('L', [
      CardDraft('zwei', 'èr', '二'),
      CardDraft('drei', 'sān', '三'),
    ]);
    final l = await d.watchLectures().first;
    expect([for (final x in l) (x.lecture.id, x.cardCount)], [(id, 2)]);
    expect([for (final c in await d.cardsFor(id)) c.hanzi], ['二', '三']);
  });

  test('rejects incomplete cards', () async {
    final id = await d.createLecture('L', []);
    expect(() => d.saveCard(id, CardDraft('a', ' ', 'c')), throwsArgumentError);
    expect(() => d.createLecture(' ', []), throwsArgumentError);
  });
}
