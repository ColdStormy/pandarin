import 'package:flutter/material.dart';

import '../db.dart';
import '../session.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../ui/widgets.dart';

/// Start screen: pick a direction and a deck, then start a session.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.lectures,
    required this.loadCards,
    required this.onStart,
    required this.onOpenSettings,
  });

  final Stream<List<LectureInfo>> lectures;
  /// With a direction, cards memorised in it are left out.
  final Future<List<VocabCard>> Function(int? lectureId, Direction? hideMemorised)
      loadCards;
  final ValueChanged<Session> onStart;
  final VoidCallback onOpenSettings;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Direction direction = Direction(Lang.hanzi, Lang.german);

  /// Selected lecture; null means all lectures.
  int? lectureId;

  /// Whether sessions skip memorised cards.
  bool memory = false;

  Future<void> _start(int? id, String deckName) async {
    final cards = await widget.loadCards(id, memory ? direction : null);
    if (!mounted) return;
    if (cards.isEmpty) {
      if (memory) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('All cards are memorised for this direction.')));
      }
      return;
    }
    widget.onStart(Session(direction, id, deckName, cards));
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
            // A lecture deleted elsewhere falls back to "all lectures".
            final selected =
                lectures.where((l) => l.lecture.id == lectureId).firstOrNull;
            final id = selected?.lecture.id;
            final deckName = selected?.lecture.name ?? 'All lectures';
            final count = selected?.cardCount ??
                lectures.fold<int>(0, (sum, l) => sum + l.cardCount);

            return CustomScrollView(slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(children: [
                  Expanded(
                    child: Center(
                      child: _StartButton(
                          onPressed: count == 0 ? null : () => _start(id, deckName)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpace.page, 0, AppSpace.page, AppSpace.xxl),
                    child: _setupCard(lectures, id, count),
                  ),
                ]),
              ),
            ]);
          },
        ),
      ),
    );
  }

  Widget _setupCard(List<LectureInfo> lectures, int? id, int count) {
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
          Text('Lecture deck', style: AppText.label),
          const SizedBox(height: AppSpace.s6),
          InputDecorator(
            decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: AppSpace.s14)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int?>(
                value: id,
                isExpanded: true,
                style: AppText.input,
                borderRadius: BorderRadius.circular(AppRadius.input),
                icon: const Icon(Icons.expand_more, color: AppColors.muted),
                items: [
                  for (final l in lectures)
                    DropdownMenuItem<int?>(
                      value: l.lecture.id,
                      child: Text(l.lecture.name,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  const DropdownMenuItem<int?>(
                      value: null, child: Text('All lectures')),
                ],
                onChanged: (v) => setState(() => lectureId = v),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s6),
          Text(
            count == 0
                ? 'No cards yet. Add some under Settings → Organize lectures.'
                : countLabel(count, 'card'),
            style: AppText.caption,
          ),
          gap,
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Memory', style: AppText.label),
            subtitle:
                Text('Skip words you already know', style: AppText.caption),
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
                Expanded(child: _chip(l, l == selected)),
              ],
            ]),
          ],
        ),
      );

  Widget _chip(Lang l, bool on) => Semantics(
        button: true,
        selected: on,
        child: Material(
          key: ValueKey('$keyPrefix-${l.name}'),
          color: on ? AppColors.primary : AppColors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.chip),
            side: BorderSide(
                color: on ? AppColors.primary : AppColors.inputBorder, width: 1.5),
          ),
          child: InkWell(
            onTap: () => onPick(l),
            child: SizedBox(
              height: AppSize.touch,
              child: Center(
                child: Text(l.label,
                    style: AppText.button.copyWith(
                        fontSize: 15, color: on ? Colors.white : AppColors.text)),
              ),
            ),
          ),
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
