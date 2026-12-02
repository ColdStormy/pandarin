import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'csv_io.dart';
import 'db.dart';

void _say(BuildContext context, String text) => ScaffoldMessenger.of(context)
    .showSnackBar(SnackBar(content: Text(text)));

/// Lets the user pick CSV files; each one becomes (or replaces) a lecture
/// named like the file.
Future<void> importLectures(BuildContext context) async {
  final files = await FilePicker.pickFiles(
      type: FileType.custom, allowedExtensions: ['csv']);
  if (files.isEmpty) return;

  var imported = 0, skippedRows = 0;
  final failed = <String>[];
  for (final f in files) {
    try {
      final r = parseLectureCsv(utf8.decode(await f.readAsBytes()));
      if (r.cards.isEmpty) throw const FormatException('no valid rows');
      await db.importLecture(
          f.name.replaceFirst(RegExp(r'\.csv$', caseSensitive: false), ''),
          r.cards);
      imported++;
      skippedRows += r.skipped;
    } catch (_) {
      failed.add(f.name);
    }
  }
  if (!context.mounted) return;
  _say(
      context,
      [
        'Imported ${imported == 1 ? '1 lecture' : '$imported lectures'}',
        if (skippedRows > 0) '$skippedRows invalid rows skipped',
        if (failed.isNotEmpty) 'failed: ${failed.join(', ')}',
      ].join(' · '));
}

/// Writes the chosen lectures as CSV files. Returns false if the user
/// cancelled or it failed, true when everything was written.
Future<bool> exportLectures(BuildContext context, Set<int> ids) async {
  try {
    final lectures = [
      for (final i in await db.watchLectures().first)
        if (ids.contains(i.lecture.id)) i.lecture,
    ];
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
          'Exported ${lectures.length == 1 ? '1 lecture' : '${lectures.length} lectures'}'
          '${dir == null ? '' : ' to ${dir.toFilePath()}'}');
    }
    return true;
  } catch (e) {
    if (context.mounted) _say(context, 'Export failed: $e');
    return false;
  }
}
