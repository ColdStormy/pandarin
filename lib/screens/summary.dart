import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../session.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../ui/widgets.dart';

/// Result of a [Session]: accuracy, counts and every answered word with its
/// outcome. Cards left over from finishing early do not appear.
class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.session, required this.onHome});

  final Session session;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            // Table height = what is left below header and stats and above the
            // pinned button (about 100 + 330); never less than 180.
            final tableMax = math.max(180.0, box.maxHeight - 430);
            return Column(children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _header(),
                      _stats(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                            AppSpace.xl, AppSpace.xl, AppSpace.xl, AppSpace.s10),
                        child: Text('All words', style: AppText.sectionTitle),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                            AppSpace.page, 0, AppSpace.page, AppSpace.l),
                        child: _table(tableMax),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpace.page, AppSpace.l, AppSpace.page, 28),
                child: FilledButton(
                  style: AppButtons.large,
                  onPressed: onHome,
                  child: const Text('Back to home'),
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }

  Widget _header() => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.xl, 28, AppSpace.xl, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionLabel('Session complete'),
            const SizedBox(height: AppSpace.s6),
            TitleWithSubtitle(
              session.deckName,
              session.direction.label,
              titleStyle: AppText.headline,
              subtitleStyle: AppText.bodySecondary,
            ),
          ],
        ),
      );

  Widget _stats() => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.page, AppSpace.l, AppSpace.page, 0),
        child: SurfaceCard(
          radius: AppRadius.cardLarge,
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Row(children: [
            _AccuracyRing(session.accuracy),
            const SizedBox(width: AppSpace.xxl),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Count(session.done, 'cards', AppColors.text),
                  const SizedBox(height: AppSpace.s10),
                  _Count(session.right, 'right', AppColors.successText),
                  const SizedBox(height: AppSpace.s10),
                  _Count(session.wrong, 'wrong', AppColors.errorText),
                ],
              ),
            ),
          ]),
        ),
      );

  Widget _table(double maxHeight) => CardTable(
        radius: AppRadius.card,
        maxHeight: maxHeight,
        trailingHeader: 'Result',
        rows: [
          for (final c in session.cards.where((c) => session.results.containsKey(c.id)))
            () {
              final right = session.results[c.id]!;
              return CardRow(
                c.german,
                c.pinyin,
                c.hanzi,
                tint: right ? null : AppColors.errorField,
                trailing: ResultBadge(right: right),
              );
            }(),
        ],
      );
}

class _Count extends StatelessWidget {
  const _Count(this.value, this.label, this.color);

  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 28),
            child: Text('$value',
                style: AppText.inter(24, FontWeight.w700, color: color)),
          ),
          const SizedBox(width: AppSpace.s),
          Text(label,
              style: AppText.inter(15, FontWeight.w400, color: AppColors.muted)),
        ],
      );
}

/// Ring showing [accuracy] (0..1) with the percentage in the middle.
class _AccuracyRing extends StatelessWidget {
  const _AccuracyRing(this.accuracy);
  final double accuracy;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: 112,
        child: Stack(alignment: Alignment.center, children: [
          ExcludeSemantics(
            child: CustomPaint(
                size: const Size.square(112), painter: _RingPainter(accuracy)),
          ),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${(accuracy * 100).round()}%',
                style: AppText.inter(28, FontWeight.w700).copyWith(height: 1)),
            const SizedBox(height: 2),
            Text('correct', style: AppText.inter(12, FontWeight.w400, color: AppColors.muted)),
          ]),
        ]),
      );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.accuracy);
  final double accuracy;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const radius = 48.0;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    canvas.drawCircle(center, radius, stroke..color = AppColors.border);
    if (accuracy > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * accuracy,
        false,
        stroke
          ..color = AppColors.success
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.accuracy != accuracy;
}
