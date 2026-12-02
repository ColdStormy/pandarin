import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'csv_io.dart';
import 'db.dart';
import 'ui/widgets.dart';

void _say(BuildContext context, String text) => ScaffoldMessenger.of(context)
    .showSnackBar(SnackBar(content: Text(text)));

/// Imports one CSV file as the lecture named like the file (without `.csv`),
/// replacing that lecture's cards if it exists. Returns the number of skipped
/// rows; throws [FormatException] if no row is valid.
Future<int> importLectureFile(AppDb db, String fileName, String text) async {
  final r = parseLectureCsv(text);
  if (r.cards.isEmpty) throw const FormatException('no valid rows');
  await db.importLecture(
      fileName.replaceFirst(RegExp(r'\.csv$', caseSensitive: false), ''), r.cards);
  return r.skipped;
}

/// Lets the user pick CSV files; each one becomes (or replaces) a lecture
/// named like the file.
Future<void> importLectures(BuildContext context, AppDb db) async {
  final files = await FilePicker.pickFiles(
      type: FileType.custom, allowedExtensions: ['csv']);
  if (files.isEmpty) return;

  var imported = 0, skippedRows = 0;
  final failed = <String>[];
  for (final f in files) {
    try {
      skippedRows +=
          await importLectureFile(db, f.name, utf8.decode(await f.readAsBytes()));
      imported++;
    } catch (_) {
      failed.add(f.name);
    }
  }
  if (!context.mounted) return;
  _say(
      context,
      [
        'Imported ${countLabel(imported, 'lecture')}',
        if (skippedRows > 0) '$skippedRows invalid rows skipped',
        if (failed.isNotEmpty) 'failed: ${failed.join(', ')}',
      ].join(' · '));
}

/// Writes the chosen lectures as CSV files. Returns false if the user
/// cancelled or it failed, true when everything was written.
Future<bool> exportLectures(BuildContext context, AppDb db, Set<int> ids) async {
  try {
    final lectures = await db.lecturesByIds(ids);
    // On Android the picked folder is a content:// URI that dart:io cannot
    // write to, so there each file goes through the system save dialog.
    final dir = Platform.isAndroid ? null : await FilePicker.pickDirectory();
    if (!Platform.isAndroid && dir == null) return false;

    for (final l in lectures) {
      final csv = lectureToCsv(await db.cardsFor(l.id));
      final name = '${safeFileName(l.name)}.csv';
      if (dir == null) {
        final saved = await FilePicker.saveFile(
            fileName: name,
            bytes: utf8.encode(csv),
            mimeType: 'text/csv');
        if (saved == null) return false;
      } else {
        await File('${dir.toFilePath()}${Platform.pathSeparator}$name')
            .writeAsString(csv);
      }
    }
    if (context.mounted) {
      _say(context,
          'Exported ${countLabel(lectures.length, 'lecture')}'
          '${dir == null ? '' : ' to ${dir.toFilePath()}'}');
    }
    return true;
  } catch (e) {
    if (context.mounted) _say(context, 'Export failed: $e');
    return false;
  }
}
