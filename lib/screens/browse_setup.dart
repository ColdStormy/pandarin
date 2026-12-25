import 'package:flutter/material.dart';

import '../db.dart';
import '../session.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../ui/widgets.dart';

/// Pick the lectures to browse and what the card front shows.
class BrowseSetupScreen extends StatefulWidget {
  const BrowseSetupScreen({
    super.key,
    required this.lectures,
    required this.choice,
    required this.onStart,
  });

  final Stream<List<LectureInfo>> lectures;

  /// Updated in place, so it is still there when the screen is opened again.
  final BrowseChoice choice;

  /// Gets the ticked lectures and the name to show above the cards.
  final void Function(Set<int> lectureIds, String deckName) onStart;

  @override
  State<BrowseSetupScreen> createState() => _BrowseSetupScreenState();
}

class _BrowseSetupScreenState extends State<BrowseSetupScreen> {
  BrowseChoice get choice => widget.choice;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<LectureInfo>>(
        stream: widget.lectures,
        builder: (context, snap) {
          final items = snap.data ?? const <LectureInfo>[];
          // Deleted lectures drop out.
          final chosen = [
            for (final i in items)
              if (choice.lectureIds.contains(i.lecture.id)) i,
          ];
          final ids = {for (final i in chosen) i.lecture.id};
          final all = items.isNotEmpty && chosen.length == items.length;
          final hasCards = chosen.any((i) => i.cardCount > 0);
          return Scaffold(
            appBar: AppBar(
              title: const Text('Browse cards'),
              actions: [
                if (items.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(() => choice.lectureIds =
                        all ? {} : {for (final i in items) i.lecture.id}),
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
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.page, vertical: AppSpace.s),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpace.s10),
                          itemBuilder: (context, i) {
                            final info = items[i];
                            final id = info.lecture.id;
                            return LectureCheckTile(
                              name: info.lecture.name,
                              cardCount: info.cardCount,
                              selected: ids.contains(id),
                              onChanged: (on) => setState(() =>
                                  choice.lectureIds = on
                                      ? {...ids, id}
                                      : ids.difference({id})),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpace.page),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Card front', style: AppText.label),
                      const SizedBox(height: AppSpace.s6),
                      Row(children: [
                        Expanded(child: _front('Hanzi + Pinyin', false)),
                        const SizedBox(width: AppSpace.s),
                        Expanded(child: _front('German', true)),
                      ]),
                      const SizedBox(height: AppSpace.l),
                      FilledButton(
                        style: AppButtons.large,
                        onPressed: !hasCards
                            ? null
                            : () => widget.onStart(
                                ids,
                                chosen.length == 1
                                    ? chosen.single.lecture.name
                                    : all
                                        ? 'All lectures'
                                        : countLabel(chosen.length, 'lecture')),
                        child: const Text('Start'),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          );
        },
      );

  Widget _front(String label, bool german) => ChoiceButton(
        label: label,
        selected: choice.germanFront == german,
        onTap: () => setState(() => choice.germanFront = german),
      );
}
