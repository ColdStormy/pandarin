import 'package:flutter/material.dart';

import '../db.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../ui/widgets.dart';

/// The words of one lecture: edit, add and remove.
/// Holding a row selects it, to delete several at once.
class LectureWordsScreen extends StatefulWidget {
  const LectureWordsScreen({
    super.key,
    required this.lecture,
    required this.cards,
    required this.scores,
    required this.threshold,
    required this.onSave,
    required this.onRemove,
  });

  final Lecture lecture;
  final Stream<List<VocabCard>> cards;

  /// Percentage of right answers by card id; absent if never practised.
  final Stream<Map<int, int>> scores;
  final Stream<int> threshold;

  /// [id] is null for a new word.
  final Future<void> Function(CardDraft draft, {int? id}) onSave;
  final Future<void> Function(int id) onRemove;

  @override
  State<LectureWordsScreen> createState() => _LectureWordsScreenState();
}

class _LectureWordsScreenState extends State<LectureWordsScreen> {
  final selected = <int>{};

  void _toggle(int id) => setState(() {
        if (!selected.remove(id)) selected.add(id);
      });

  void _clear() => setState(selected.clear);

  /// True once the words are removed.
  Future<bool> _delete(List<VocabCard> doomed) async {
    final confirmed = await confirmDelete(
      context,
      doomed.length == 1
          ? 'Delete “${doomed.single.german}”?'
          : 'Delete ${countLabel(doomed.length, 'word')}?',
      'This cannot be undone.',
    );
    if (!confirmed) return false;
    for (final card in doomed) {
      await widget.onRemove(card.id);
    }
    return true;
  }

  Future<void> _deleteSelected(List<VocabCard> doomed) async {
    if (await _delete(doomed) && mounted) _clear();
  }

  void _openDialog([VocabCard? card]) => showAppDialog(
        context,
        _WordDialog(
          card: card,
          onSave: (draft) => widget.onSave(draft, id: card?.id),
          onDelete: card == null ? null : () => _delete([card]),
        ),
      );

  @override
  Widget build(BuildContext context) => StreamBuilder<int>(
        stream: widget.threshold,
        builder: (context, min) => StreamBuilder<Map<int, int>>(
          stream: widget.scores,
          builder: (context, scores) =>
              _page(min.data, scores.data ?? const {}),
        ),
      );

  Widget _page(int? min, Map<int, int> scoreById) {
    return StreamBuilder<List<VocabCard>>(
      stream: widget.cards,
      builder: (context, snap) {
        final items = snap.data;
        final chosen = [
          for (final c in items ?? const <VocabCard>[])
            if (selected.contains(c.id)) c,
        ];
        final selecting = chosen.isNotEmpty;
        return PopScope(
          canPop: !selecting,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _clear();
          },
          child: Scaffold(
            appBar: selecting
                ? selectionAppBar(
                    count: chosen.length, onClear: _clear, toolbarHeight: 72)
                : AppBar(
                    toolbarHeight: 72,
                    title: TitleWithSubtitle(
                      widget.lecture.name,
                      items == null
                          ? ''
                          : '${countLabel(items.length, 'word')} · Tap a word to edit',
                    ),
                  ),
            floatingActionButton: selecting
                ? AppFab(
                    label: 'Delete',
                    icon: Icons.delete_outline,
                    destructive: true,
                    onPressed: () => _deleteSelected(chosen))
                : AppFab(label: 'Add word', onPressed: () => _openDialog()),
            body: items == null
                ? const SizedBox.shrink()
                : ListView(
                    padding: EdgeInsets.fromLTRB(AppSpace.page, AppSpace.s,
                        AppSpace.page, listBottomPadding(context)),
                    children: [
                      SurfaceCard(
                        child: items.isEmpty
                            ? const EmptyHint('No words in this lecture yet.')
                            : Column(children: [
                                for (final (i, card) in items.indexed) ...[
                                  if (i > 0)
                                    const Divider(
                                        height: 1, color: AppColors.rowDivider),
                                  _WordRow(
                                    card: card,
                                    score: scoreById[card.id],
                                    threshold: min,
                                    selecting: selecting,
                                    selected: selected.contains(card.id),
                                    onTap: () => selecting
                                        ? _toggle(card.id)
                                        : _openDialog(card),
                                    onLongPress: () => _toggle(card.id),
                                  ),
                                ],
                              ]),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _WordRow extends StatelessWidget {
  const _WordRow({
    required this.card,
    required this.score,
    required this.threshold,
    required this.selecting,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final VocabCard card;
  final int? score, threshold;
  final bool selecting, selected;
  final VoidCallback onTap, onLongPress;

  @override
  Widget build(BuildContext context) => Semantics(
        selected: selected,
        child: Ink(
          color: selected ? AppColors.primaryTint : null,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
                child: Row(children: [
                  SizedBox(width: 84, child: HanziText(card.hanzi, size: 28)),
                  const SizedBox(width: AppSpace.l),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(card.pinyin, style: AppText.sectionTitle),
                        Text(card.german,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodySecondary),
                      ],
                    ),
                  ),
                  if (score != null && threshold != null)
                    Text('$score%',
                        style: AppText.label.copyWith(
                            color: score! > threshold!
                                ? AppColors.successText
                                : AppColors.errorText)),
                  if (selecting) ...[
                    const SizedBox(width: AppSpace.m),
                    Icon(
                      selected ? Icons.check_circle : Icons.circle_outlined,
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ],
                ]),
              ),
            ),
          ),
        ),
      );
}

/// Add (card == null) or edit dialog; confirm stays disabled until all three fields are filled.
class _WordDialog extends StatefulWidget {
  const _WordDialog(
      {required this.card, required this.onSave, required this.onDelete});

  final VocabCard? card;
  final ValueChanged<CardDraft> onSave;

  /// Asks first; true once deleted. Null for a new word.
  final Future<bool> Function()? onDelete;

  @override
  State<_WordDialog> createState() => _WordDialogState();
}

class _WordDialogState extends State<_WordDialog> {
  late final german = TextEditingController(text: widget.card?.german);
  late final pinyin = TextEditingController(text: widget.card?.pinyin);
  late final hanzi = TextEditingController(text: widget.card?.hanzi);

  @override
  void dispose() {
    for (final c in [german, pinyin, hanzi]) {
      c.dispose();
    }
    super.dispose();
  }

  CardDraft get _draft => CardDraft(german.text, pinyin.text, hanzi.text);

  void _save() => widget.onSave(_draft);

  Future<void> _delete() async {
    if (await widget.onDelete!() && mounted) Navigator.pop(context);
  }

  VoidCallback? get _onConfirm => _draft.isValid ? _save : null;

  @override
  Widget build(BuildContext context) {
    final isNew = widget.card == null;
    return AppDialog(
      title: isNew ? 'Add word' : 'Edit word',
      confirmLabel: isNew ? 'Add' : 'Save',
      onConfirm: _onConfirm,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabeledField(
            label: 'German',
            controller: german,
            autofocus: isNew,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpace.s14),
          LabeledField(
            label: 'Pinyin',
            controller: pinyin,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpace.s14),
          LabeledField(
            label: 'Hanzi',
            hanzi: true,
            controller: hanzi,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => AppDialog.confirm(context, _onConfirm),
          ),
          if (!isNew) ...[
            const SizedBox(height: AppSpace.s14),
            DeleteButton(label: 'Delete word', onPressed: _delete),
          ],
        ],
      ),
    );
  }
}
