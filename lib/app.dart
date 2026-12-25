import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'db.dart';
import 'lecture_files.dart';
import 'screens/browse.dart';
import 'screens/browse_setup.dart';
import 'screens/home.dart';
import 'screens/learn.dart';
import 'screens/lecture_new.dart';
import 'screens/lecture_select.dart';
import 'screens/lecture_words.dart';
import 'screens/lectures.dart';
import 'screens/lectures_export.dart';
import 'screens/settings.dart';
import 'screens/summary.dart';
import 'session.dart';
import 'ui/theme.dart';

/// The app with all routes; screens get their data and actions from [db] here.
class App extends StatelessWidget {
  const App({super.key, required this.db, this.showDebugBanner = false});

  final AppDb db;

  /// Flutter's "DEBUG" ribbon; only the demo entry point turns it on.
  final bool showDebugBanner;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Pandarin',
        debugShowCheckedModeBanner: showDebugBanner,
        theme: buildTheme(),
        home: Builder(
          builder: (context) => HomeScreen(
            lectures: db.watchLectures(),
            loadCards: db.pickCards,
            onChooseDeck: (current) => Navigator.push<DeckSelection>(
              context,
              MaterialPageRoute(
                builder: (_) => LectureSelectScreen(
                    lectures: db.watchLectures(), initial: current),
              ),
            ),
            onStart: (session) => _openLearn(context, session),
            onBrowse: (choice) => _openBrowse(context, choice),
            onOpenSettings: () => _openSettings(context),
          ),
        ),
      );

  static Future<void> _push(BuildContext context, WidgetBuilder builder) =>
      Navigator.push(context, MaterialPageRoute(builder: builder));

  void _openLearn(BuildContext context, Session session) => _push(
        context,
        (context) => LearnScreen(
          session: session,
          onExit: () => Navigator.pop(context),
          onFinished: (session) => _openSummary(context, session),
          onResult: (id, correct) =>
              db.recordResult(id, session.direction, correct),
        ),
      );

  void _openBrowse(BuildContext context, BrowseChoice choice) {
    var loading = false; // a second tap on Start must not open a second screen
    _push(
      context,
      (context) => BrowseSetupScreen(
        lectures: db.watchLectures(),
        choice: choice,
        onStart: (ids, deckName) async {
          if (loading) return;
          loading = true;
          final cards = await db.browseCards(ids);
          loading = false;
          if (cards.isEmpty || !context.mounted) return;
          // Replaces the setup, so closing the cards goes to Home.
          await Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => BrowseScreen(
                cards: cards,
                deckName: deckName,
                germanFront: choice.germanFront,
                onExit: () => Navigator.pop(context),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Replaces the finished session, so back from the summary goes to Home.
  void _openSummary(BuildContext context, Session session) =>
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => SummaryScreen(
            session: session,
            onHome: () => Navigator.popUntil(context, (route) => route.isFirst),
          ),
        ),
      );

  void _openSettings(BuildContext context) => _push(
        context,
        (context) => SettingsScreen(
          onOpenLectures: () => _openLectures(context),
          onImport: () => importLectures(context, db),
          onExport: () => _openExport(context),
          threshold: db.watchThreshold(),
          onThreshold: db.setThreshold,
          minAnswers: db.watchMinAnswers(),
          onMinAnswers: db.setMinAnswers,
          version: PackageInfo.fromPlatform().then((info) => info.version),
        ),
      );

  void _openExport(BuildContext context) => _push(
        context,
        (_) => LecturesExportScreen(
          lectures: db.watchLectures(),
          onExport: (ids) => exportLectures(context, db, ids),
        ),
      );

  void _openLectures(BuildContext context) => _push(
        context,
        (context) => LecturesScreen(
          lectures: db.watchLectures(),
          onRename: db.renameLecture,
          onDelete: db.deleteLecture,
          onOpen: (lecture) => _openWords(context, lecture),
          onNew: () => _openNewLecture(context),
        ),
      );

  void _openWords(BuildContext context, Lecture lecture) => _push(
        context,
        (_) => LectureWordsScreen(
          lecture: lecture,
          cards: db.watchCards(lecture.id),
          scores: db.watchScores(lecture.id),
          threshold: db.watchThreshold(),
          onSave: (draft, {id}) => db.saveCard(lecture.id, draft, id: id),
          onRemove: db.removeCard,
        ),
      );

  void _openNewLecture(BuildContext context) =>
      _push(context, (_) => LectureNewScreen(onSave: db.createLecture));
}
