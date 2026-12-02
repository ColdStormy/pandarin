import 'package:flutter/material.dart';

import 'db.dart';
import 'lecture_files.dart';
import 'screens/home.dart';
import 'screens/learn.dart';
import 'screens/lecture_new.dart';
import 'screens/lecture_words.dart';
import 'screens/lectures.dart';
import 'screens/lectures_export.dart';
import 'screens/settings.dart';
import 'screens/summary.dart';
import 'session.dart';
import 'ui/theme.dart';

void main() {
  // buildTheme() loads fonts, which needs the bindings; runApp would be too late.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MaterialApp(
    title: 'Chinese Learnapp',
    theme: buildTheme(),
    home: Builder(
      builder: (context) => HomeScreen(
        lectures: db.watchLectures(),
        loadCards: db.cardsFor,
        onStart: (session) => _openLearn(context, session),
        onOpenSettings: () => _openSettings(context),
      ),
    ),
  ));
}

void _openLearn(BuildContext context, Session session) => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LearnScreen(
          session: session,
          onExit: () => Navigator.pop(context),
          onFinished: (session) => _openSummary(context, session),
        ),
      ),
    );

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

void _openSettings(BuildContext context) => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsScreen(
          onOpenLectures: () => _openLectures(context),
          onImport: () => importLectures(context),
          onExport: () => _openExport(context),
        ),
      ),
    );

void _openExport(BuildContext context) => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LecturesExportScreen(
          lectures: db.watchLectures(),
          onExport: (ids) => exportLectures(context, ids),
        ),
      ),
    );

void _openLectures(BuildContext context) => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LecturesScreen(
          lectures: db.watchLectures(),
          onRename: db.renameLecture,
          onDelete: db.deleteLecture,
          onOpen: (lecture) => _openWords(context, lecture),
          onNew: () => _openNewLecture(context),
        ),
      ),
    );

void _openWords(BuildContext context, Lecture lecture) => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LectureWordsScreen(
          lecture: lecture,
          cards: db.watchCards(lecture.id),
          onSave: (draft, {id}) => db.saveCard(lecture.id, draft, id: id),
          onRemove: db.removeCard,
        ),
      ),
    );

void _openNewLecture(BuildContext context) => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LectureNewScreen(onSave: db.createLecture),
      ),
    );
