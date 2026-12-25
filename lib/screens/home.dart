import 'dart:math';

import 'package:flutter/material.dart';

import '../db.dart';
import '../session.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../ui/widgets.dart';

/// Start screen: pick a direction and the cards, then start a session.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.lectures,
    required this.loadCards,
    required this.onChooseDeck,
    required this.onStart,
    required this.onBrowse,
    required this.onOpenSettings,
  });

  final Stream<List<LectureInfo>> lectures;
  /// Picks the cards of a session.
  final Future<List<VocabCard>> Function(
      Set<int>? lectureIds, Direction direction, int count,
      {required bool memory}) loadCards;

  /// Lets the user change the selection; null keeps it.
  final Future<DeckSelection?> Function(DeckSelection current) onChooseDeck;
  final ValueChanged<Session> onStart;

  /// Opens card browsing; the choice is updated by what the user picks there.
  final ValueChanged<BrowseChoice> onBrowse;
  final VoidCallback onOpenSettings;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Direction direction = Direction(Lang.hanzi, Lang.german);

  DeckSelection deck = (lectureIds: null, count: 20);

  /// Whether sessions ask unknown cards before memorised ones.
  bool memory = false;

  final browse = BrowseChoice();

  Future<void> _start(Set<int>? ids, String deckName) async {
    final cards =
        await widget.loadCards(ids, direction, deck.count, memory: memory);
    if (cards.isEmpty || !mounted) return;
    widget.onStart(Session(direction, deckName, cards));
  }

  Future<void> _chooseDeck(Set<int>? ids) async {
    final picked =
        await widget.onChooseDeck((lectureIds: ids, count: deck.count));
    if (picked != null && mounted) setState(() => deck = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: AppSpace.xl,
        title: Text('Pandarin',
            style: AppText.pageTitle.copyWith(fontSize: 17, letterSpacing: -0.17)),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined, size: 26),
            onPressed: widget.onOpenSettings,
          ),
          const SizedBox(width: AppSpace.s),
        ],
      ),
      body: SafeArea(
        top: false,
        child: StreamBuilder<List<LectureInfo>>(
          stream: widget.lectures,
          builder: (context, snap) {
            final lectures = snap.data ?? const <LectureInfo>[];
            // Deleted lectures drop out; with none left it is "all" again.
            var chosen = [
              for (final l in lectures)
                if (deck.lectureIds?.contains(l.lecture.id) ?? true) l,
            ];
            if (chosen.isEmpty) chosen = lectures;
            final all = chosen.length == lectures.length;
            final ids =
                all ? null : {for (final l in chosen) l.lecture.id};
            final deckName = chosen.length == 1
                ? chosen.single.lecture.name
                : all
                    ? 'All lectures'
                    : countLabel(chosen.length, 'lecture');
            final count = min(
                deck.count, chosen.fold<int>(0, (sum, l) => sum + l.cardCount));

            return CustomScrollView(slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(children: [
                  Expanded(
                    child: Stack(children: [
                      Center(
                        child: _StartButton(
                            onPressed: count == 0
                                ? null
                                : () => _start(ids, deckName)),
                      ),
                      Positioned(
                        left: AppSpace.s,
                        bottom: AppSpace.s,
                        child: _BrowseBubble(
                            onPressed: () => widget.onBrowse(browse)),
                      ),
                    ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpace.page, 0, AppSpace.page, AppSpace.xxl),
                    child: _setupCard(chosen, ids, count),
                  ),
                ]),
              ),
            ]);
          },
        ),
      ),
    );
  }

  Widget _setupCard(List<LectureInfo> chosen, Set<int>? ids, int count) {
    const gap = SizedBox(height: AppSpace.m);
    return SurfaceCard(
      radius: AppRadius.cardLarge,
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionLabel('Session setup'),
          gap,
          Center(child: _DirectionTriangle(direction)),
          gap,
          _LangChips(
            label: 'From',
            keyPrefix: 'from',
            selected: direction.from,
            onPick: (l) => setState(() => direction = direction.withFrom(l)),
          ),
          gap,
          _LangChips(
            label: 'To',
            keyPrefix: 'to',
            selected: direction.to,
            onPick: (l) => setState(() => direction = direction.withTo(l)),
          ),
          gap,
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpace.xs),
            child: Divider(height: 1),
          ),
          gap,
          SurfaceCard(
            radius: AppRadius.input,
            child: ListTile(
              onTap: () => _chooseDeck(ids),
              title: Text(
                  '${countLabel(count, 'card')} from '
                  '${countLabel(chosen.length, 'lecture')}',
                  style: AppText.buttonLarge),
              subtitle: Text(
                count == 0
                    ? 'No cards yet. Add some under Settings → Organize lectures.'
                    : chosen.map((l) => l.lecture.name).join(', '),
                maxLines: count == 0 ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption,
              ),
              trailing:
                  const Icon(Icons.chevron_right, color: AppColors.muted),
            ),
          ),
          gap,
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Memory', style: AppText.label),
            subtitle:
                Text("Ask words you don't know first", style: AppText.caption),
            value: memory,
            onChanged: (v) => setState(() => memory = v),
          ),
        ],
      ),
    );
  }
}

/// Big round start button; dimmed and inert when [onPressed] is null.
class _StartButton extends StatelessWidget {
  const _StartButton({required this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: 'Start learning',
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: AppColors.primaryRing, spreadRadius: 10),
              BoxShadow(
                  color: Color(0x591F4E9E), offset: Offset(0, 12), blurRadius: 28),
            ],
          ),
          child: Material(
            color: AppColors.primary,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: SizedBox.square(
                dimension: 176,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('学',
                        style: AppText.hanzi(60, serif: true, color: Colors.white)
                            .copyWith(height: 1)),
                    const SizedBox(height: AppSpace.s6),
                    Text('Start learning',
                        style: AppText.button.copyWith(color: Colors.white)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small round button beside the start button that opens card browsing.
class _BrowseBubble extends StatelessWidget {
  const _BrowseBubble({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Browse cards',
        excludeSemantics: true,
        onTap: onPressed,
        child: Material(
          key: const Key('browse-bubble'),
          color: AppColors.surface,
          shape: const CircleBorder(
              side: BorderSide(color: AppColors.primary, width: 2)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox.square(
              dimension: 76,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('卡',
                      style: AppText.hanzi(26, serif: true, color: AppColors.primary)
                          .copyWith(height: 1.1)),
                  Text('Cards',
                      style: AppText.inter(12, FontWeight.w600,
                          color: AppColors.primary)),
                ],
              ),
            ),
          ),
        ),
      );
}

/// Row of three equal toggle buttons, one per language.
class _LangChips extends StatelessWidget {
  const _LangChips({
    required this.label,
    required this.keyPrefix,
    required this.selected,
    required this.onPick,
  });

  final String label, keyPrefix;
  final Lang selected;
  final ValueChanged<Lang> onPick;

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        label: label,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppText.label),
            const SizedBox(height: AppSpace.s6),
            Row(children: [
              for (final (i, l) in Lang.values.indexed) ...[
                if (i > 0) const SizedBox(width: AppSpace.s),
                Expanded(
                  child: ChoiceButton(
                    key: ValueKey('$keyPrefix-${l.name}'),
                    label: l.label,
                    selected: l == selected,
                    onTap: () => onPick(l),
                  ),
                ),
              ],
            ]),
          ],
        ),
      );
}

/// Triangle of the three languages with an arrow for the chosen direction.
/// Geometry is the prototype's 150 x 100 SVG.
class _DirectionTriangle extends StatelessWidget {
  const _DirectionTriangle(this.direction);
  final Direction direction;

  static const _pos = {
    Lang.hanzi: Offset(75, 16),
    Lang.pinyin: Offset(26, 68),
    Lang.german: Offset(124, 68),
  };

  @override
  Widget build(BuildContext context) {
    Widget label(Lang l, {required double left, required double top, double? width}) {
      final active = l == direction.from || l == direction.to;
      return Positioned(
        left: left,
        top: top,
        width: width,
        child: Text(l.label,
            textAlign: width == null ? TextAlign.start : TextAlign.center,
            style: AppText.label.copyWith(
                color: active ? AppColors.text : AppColors.muted)),
      );
    }

    return Semantics(
      label: 'Direction: ${direction.from.label} to ${direction.to.label}',
      image: true,
      excludeSemantics: true,
      child: SizedBox(
        width: 150,
        height: 100,
        child: Stack(children: [
          CustomPaint(size: const Size(150, 100), painter: _TrianglePainter(direction)),
          label(Lang.hanzi, left: 93, top: 8),
          label(Lang.pinyin, left: 26 - 30, top: 83, width: 60),
          label(Lang.german, left: 124 - 30, top: 83, width: 60),
        ]),
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  _TrianglePainter(this.direction);
  final Direction direction;

  @override
  void paint(Canvas canvas, Size size) {
    const pos = _DirectionTriangle._pos;
    final edge = Paint()
      ..color = AppColors.inputBorder
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(pos[Lang.hanzi]!, pos[Lang.pinyin]!, edge);
    canvas.drawLine(pos[Lang.hanzi]!, pos[Lang.german]!, edge);
    canvas.drawLine(pos[Lang.pinyin]!, pos[Lang.german]!, edge);

    // Arrow from `from` to `to`, kept clear of both nodes.
    final a = pos[direction.from]!, b = pos[direction.to]!;
    final d = b - a;
    final u = d / d.distance;
    final n = Offset(-u.dy, u.dx);
    final tip = b - u * 14;
    canvas.drawLine(
      a + u * 13,
      tip - u * 8,
      Paint()
        ..color = AppColors.primary
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(tip.dx - u.dx * 11 + n.dx * 6, tip.dy - u.dy * 11 + n.dy * 6)
        ..lineTo(tip.dx - u.dx * 11 - n.dx * 6, tip.dy - u.dy * 11 - n.dy * 6)
        ..close(),
      Paint()..color = AppColors.primary,
    );

    for (final l in Lang.values) {
      final active = l == direction.from || l == direction.to;
      canvas.drawCircle(
        pos[l]!,
        11,
        Paint()..color = l == direction.from ? AppColors.primary : AppColors.surface,
      );
      canvas.drawCircle(
        pos[l]!,
        11,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = active ? AppColors.primary : AppColors.dashed,
      );
    }
  }

  @override
  bool shouldRepaint(_TrianglePainter old) =>
      old.direction.from != direction.from || old.direction.to != direction.to;
}
