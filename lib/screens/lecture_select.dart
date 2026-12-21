import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../db.dart';
import '../session.dart';
import '../ui/tokens.dart';
import '../ui/widgets.dart';

/// Pick the lectures and the number of cards for the next sessions.
/// "Done" pops the new [DeckSelection]; going back pops nothing.
class LectureSelectScreen extends StatefulWidget {
  const LectureSelectScreen({
    super.key,
    required this.lectures,
    required this.initial,
  });

  final Stream<List<LectureInfo>> lectures;
  final DeckSelection initial;

  @override
  State<LectureSelectScreen> createState() => _LectureSelectScreenState();
}

class _LectureSelectScreenState extends State<LectureSelectScreen> {
  /// Null means all lectures.
  late Set<int>? selected = widget.initial.lectureIds;
  late final countController =
      TextEditingController(text: '${widget.initial.count}');

  @override
  void dispose() {
    countController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<LectureInfo>>(
        stream: widget.lectures,
        builder: (context, snap) {
          final items = snap.data ?? const <LectureInfo>[];
          final ids = {for (final i in items) i.lecture.id};
          final chosen = selected?.intersection(ids) ?? ids;
          final all = ids.isNotEmpty && chosen.length == ids.length;
          final count = int.tryParse(countController.text) ?? 0;
          return Scaffold(
            appBar: AppBar(
              title: const Text('Choose lectures'),
              actions: [
                if (items.isNotEmpty)
                  TextButton(
                    onPressed: () =>
                        setState(() => selected = all ? {} : null),
                    child: Text(all ? 'Clear' : 'Select all'),
                  ),
              ],
            ),
            body: SafeArea(
              top: false,
              child: Column(children: [
                Expanded(
                  child: items.isEmpty
                      ? const EmptyHint('No lectures yet.')
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(AppSpace.page,
                              AppSpace.s, AppSpace.page, AppSpace.s),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpace.s10),
                          itemBuilder: (context, i) {
                            final info = items[i];
                            final id = info.lecture.id;
                            return LectureCheckTile(
                              name: info.lecture.name,
                              cardCount: info.cardCount,
                              selected: chosen.contains(id),
                              onChanged: (on) => setState(() => selected = on
                                  ? {...chosen, id}
                                  : chosen.difference({id})),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpace.page),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: countController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(
                            labelText: 'Number of cards'),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: AppSpace.m),
                      FilledButton(
                        onPressed: chosen.isEmpty || count < 1
                            ? null
                            : () => Navigator.pop<DeckSelection>(context, (
                                  lectureIds: all ? null : chosen,
                                  count: count,
                                )),
                        child: const Text('Done'),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          );
        },
      );
}
