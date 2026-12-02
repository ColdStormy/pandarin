import 'package:flutter/material.dart';

import '../db.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../ui/widgets.dart';

/// Create a lecture with its cards; nothing is stored until "Save".
class LectureNewScreen extends StatefulWidget {
  const LectureNewScreen({super.key, required this.onSave});

  final Future<int> Function(String name, List<CardDraft> cards) onSave;

  @override
  State<LectureNewScreen> createState() => _LectureNewScreenState();
}

class _LectureNewScreenState extends State<LectureNewScreen> {
  final name = TextEditingController();
  final german = TextEditingController();
  final pinyin = TextEditingController();
  final hanzi = TextEditingController();
  final cards = <CardDraft>[];
  bool showError = false, saving = false;

  @override
  void dispose() {
    for (final c in [name, german, pinyin, hanzi]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _canSave => name.text.trim().isNotEmpty && !saving;

  void _addCard() {
    final card = CardDraft(german.text, pinyin.text, hanzi.text);
    if (!card.isValid) {
      setState(() => showError = true);
      return;
    }
    setState(() {
      cards.add(card);
      showError = false;
    });
    german.clear();
    pinyin.clear();
    hanzi.clear();
  }

  Future<void> _save() async {
    setState(() => saving = true);
    try {
      await widget.onSave(name.text.trim(), List.of(cards));
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void _clearError(String _) {
    if (showError) setState(() => showError = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New lecture'),
        actions: [
          TextButton(
            onPressed: _canSave ? _save : null,
            style: TextButton.styleFrom(
                textStyle:
                    AppText.button.copyWith(fontWeight: FontWeight.w700)),
            child: const Text('Save'),
          ),
          const SizedBox(width: AppSpace.s),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpace.page, AppSpace.s, AppSpace.page, AppSpace.xxl),
        children: [
          LabeledField(
            label: 'Lecture name',
            hint: 'Lecture name',
            controller: name,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpace.s14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
            child: Text('Cards · ${cards.length}', style: AppText.sectionTitle),
          ),
          const SizedBox(height: AppSpace.s),
          CardTable(
            maxHeight: 200,
            rows: [for (final c in cards) CardRow(c.german, c.pinyin, c.hanzi)],
            emptyText: 'No cards yet. Add the first one below.',
          ),
          const SizedBox(height: AppSpace.s14),
          _addCardForm(),
        ],
      ),
    );
  }

  Widget _addCardForm() {
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpace.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Add a card', style: AppText.sectionTitle),
          const SizedBox(height: AppSpace.s10),
          LabeledField(
            label: 'German',
            hint: 'e.g. Hallo',
            controller: german,
            onChanged: _clearError,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpace.s10),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: LabeledField(
                label: 'Pinyin',
                hint: 'e.g. nǐ hǎo',
                controller: pinyin,
                onChanged: _clearError,
                textInputAction: TextInputAction.next,
              ),
            ),
            const SizedBox(width: AppSpace.s10),
            Expanded(
              child: LabeledField(
                label: 'Hanzi',
                hint: 'e.g. 你好',
                hanzi: true,
                controller: hanzi,
                onChanged: _clearError,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addCard(),
              ),
            ),
          ]),
          Semantics(
            liveRegion: true,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 18),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
                child: Text(
                  showError
                      ? 'Fill in German, pinyin and hanzi to add a card.'
                      : '',
                  style: AppText.caption.copyWith(
                      color: AppColors.errorText, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
          FilledButton.icon(
            onPressed: _addCard,
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Add card'),
          ),
        ],
      ),
    );
  }
}
