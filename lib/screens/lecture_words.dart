import 'package:flutter/material.dart';

import '../db.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../ui/widgets.dart';

/// The words of one lecture: edit, add and remove.
class LectureWordsScreen extends StatelessWidget {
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

  void _openDialog(BuildContext context, [VocabCard? card]) => showAppDialog(
        context,
        _WordDialog(card: card, onSave: (draft) => onSave(draft, id: card?.id)),
      );

  @override
  Widget build(BuildContext context) => StreamBuilder<int>(
        stream: threshold,
        builder: (context, min) => StreamBuilder<Map<int, int>>(
          stream: scores,
          builder: (context, scores) =>
              _page(min.data, scores.data ?? const {}),
        ),
      );

  Widget _page(int? min, Map<int, int> scoreById) {
    return StreamBuilder<List<VocabCard>>(
      stream: cards,
      builder: (context, snap) {
        final items = snap.data;
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 72,
            title: TitleWithSubtitle(
              lecture.name,
              items == null
                  ? ''
                  : '${countLabel(items.length, 'word')} · Tap a word to edit',
            ),
          ),
          floatingActionButton:
              AppFab(label: 'Add word', onPressed: () => _openDialog(context)),
          body: items == null
              ? const SizedBox.shrink()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpace.page, AppSpace.s, AppSpace.page, AppSpace.fabClearance),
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
                                  onEdit: () => _openDialog(context, card),
                                  onRemove: () => onRemove(card.id),
                                ),
                              ],
                            ]),
                    ),
                  ],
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
    required this.onEdit,
    required this.onRemove,
  });

  final VocabCard card;
  final int? score, threshold;
  final VoidCallback onEdit, onRemove;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
          child: InkWell(
            onTap: onEdit,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 8, 8),
                child: Row(children: [
                  SizedBox(
                      width: 84, child: HanziText(card.hanzi, size: 28)),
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
                ]),
              ),
            ),
          ),
        ),
        if (score != null && threshold != null)
          Text('$score%',
              style: AppText.label.copyWith(
                  color: score! > threshold!
                      ? AppColors.successText
                      : AppColors.errorText)),
        IconButton(
          tooltip: 'Remove ${card.german}',
          icon: const Icon(Icons.delete_outline, size: 22),
          color: AppColors.errorText,
          onPressed: onRemove,
        ),
        const SizedBox(width: AppSpace.s),
      ]);
}

/// Add (card == null) or edit dialog; confirm stays disabled until all three fields are filled.
class _WordDialog extends StatefulWidget {
  const _WordDialog({required this.card, required this.onSave});

  final VocabCard? card;
  final ValueChanged<CardDraft> onSave;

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
        ],
      ),
    );
  }
}
