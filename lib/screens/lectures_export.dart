import 'package:flutter/material.dart';

import '../db.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../ui/widgets.dart';

/// Pick lectures to export as CSV files. [onExport] returns true when the
/// files were written (the screen then closes) and false if cancelled.
class LecturesExportScreen extends StatefulWidget {
  const LecturesExportScreen({
    super.key,
    required this.lectures,
    required this.onExport,
  });

  final Stream<List<LectureInfo>> lectures;
  final Future<bool> Function(Set<int> lectureIds) onExport;

  @override
  State<LecturesExportScreen> createState() => _LecturesExportScreenState();
}

class _LecturesExportScreenState extends State<LecturesExportScreen> {
  final selected = <int>{};
  bool busy = false;

  Future<void> _export() async {
    setState(() => busy = true);
    final done = await widget.onExport({...selected});
    if (!mounted) return;
    if (done) {
      Navigator.pop(context);
    } else {
      setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<LectureInfo>>(
        stream: widget.lectures,
        builder: (context, snap) {
          final items = snap.data ?? const <LectureInfo>[];
          final ids = {for (final i in items) i.lecture.id};
          selected.retainAll(ids); // a lecture may have been deleted meanwhile
          final all = ids.isNotEmpty && selected.length == ids.length;
          return Scaffold(
            appBar: AppBar(
              title: const Text('Export lectures'),
              actions: [
                if (items.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(() {
                      all ? selected.clear() : selected.addAll(ids);
                    }),
                    child: Text(all ? 'Clear' : 'Select all'),
                  ),
              ],
            ),
            body: items.isEmpty
                ? const EmptyHint('No lectures to export yet.')
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpace.page, AppSpace.s, AppSpace.page, AppSpace.s),
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpace.s10),
                    itemBuilder: (context, i) {
                      final info = items[i];
                      final id = info.lecture.id;
                      return SurfaceCard(
                        child: CheckboxListTile(
                          value: selected.contains(id),
                          onChanged: (on) => setState(() =>
                              on == true ? selected.add(id) : selected.remove(id)),
                          title: Text(info.lecture.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.buttonLarge),
                          subtitle: Text(countLabel(info.cardCount, 'word'),
                              style: AppText.bodySecondary),
                        ),
                      );
                    },
                  ),
            bottomNavigationBar: SafeArea(
              minimum: const EdgeInsets.all(AppSpace.page),
              child: FilledButton(
                onPressed: selected.isEmpty || busy ? null : _export,
                child: Text(selected.isEmpty
                    ? 'Export'
                    : 'Export ${countLabel(selected.length, 'lecture')}'),
              ),
            ),
          );
        },
      );
}
