import 'dart:math';

import 'package:flutter/material.dart';

import '../ui/tokens.dart';

const _emoji = ['🎉', '✨', '🌟', '🥳', '👏', '💯', '🎊', '🌸', '🐼', '🍀', '🔥', '🥇'];

double _lerp(double a, double b, double t) => a + (b - a) * t;

class _Particle {
  _Particle(Random r)
      : emoji = _emoji[r.nextInt(_emoji.length)],
        left = 6 + r.nextDouble() * 84, // percent of the width
        size = 22 + r.nextDouble() * 18,
        delayMs = r.nextInt(201),
        durationMs = 900 + r.nextInt(601);

  final String emoji;
  final double left, size;
  final int delayMs, durationMs;
}

/// One big emoji popping in plus nine floating up; plays once when created.
class Burst extends StatefulWidget {
  const Burst({super.key});

  @override
  State<Burst> createState() => _BurstState();
}

class _BurstState extends State<Burst> with SingleTickerProviderStateMixin {
  static const _totalMs = 1700; // longest particle: 200 ms delay + 1500 ms
  final _random = Random();
  late final bigEmoji = _emoji[_random.nextInt(_emoji.length)];
  late final particles = List.generate(9, (_) => _Particle(_random));
  late final controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: _totalMs))
    ..forward();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  /// (scale, opacity) of the big emoji at [t] in 0..1 of its 1000 ms.
  (double, double) _pop(double t) {
    if (t < 0.25) return (_lerp(0.2, 1.25, t / 0.25), _lerp(0, 1, t / 0.25));
    final opacity = _lerp(1, 0, (t - 0.25) / 0.75);
    if (t < 0.55) return (_lerp(1.25, 1, (t - 0.25) / 0.3), opacity);
    return (_lerp(1, 1.05, (t - 0.55) / 0.45), opacity);
  }

  /// (dy, scale, opacity) of a particle at [p] in 0..1 of its own duration.
  (double, double, double) _float(double p) {
    if (p < 0.15) {
      final q = p / 0.15;
      return (_lerp(0, -20, q), _lerp(0.5, 1, q), q);
    }
    final q = (p - 0.15) / 0.85;
    return (_lerp(-20, -260, q), 1, 1 - q);
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.learnCard),
          child: LayoutBuilder(
            builder: (context, box) => AnimatedBuilder(
              animation: controller,
              builder: (context, _) {
                final ms = controller.value * _totalMs;
                final (scale, opacity) = _pop((ms / 1000).clamp(0.0, 1.0).toDouble());
                return Stack(children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: box.maxHeight * 0.3,
                    child: Opacity(
                      opacity: opacity.clamp(0.0, 1.0).toDouble(),
                      child: Transform.scale(
                        scale: scale,
                        child: Text(bigEmoji,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 96, height: 1)),
                      ),
                    ),
                  ),
                  for (final p in particles)
                    () {
                      final (dy, s, o) =
                          _float(((ms - p.delayMs) / p.durationMs)
                              .clamp(0.0, 1.0)
                              .toDouble());
                      return Positioned(
                        left: box.maxWidth * p.left / 100,
                        bottom: box.maxHeight * 0.24,
                        child: Transform.translate(
                          offset: Offset(0, dy),
                          child: Transform.scale(
                            scale: s,
                            child: Opacity(
                              opacity: o,
                              child: Text(p.emoji,
                                  style: TextStyle(fontSize: p.size, height: 1)),
                            ),
                          ),
                        ),
                      );
                    }(),
                ]);
              },
            ),
          ),
        ),
      );
}

/// Shakes [child] sideways for 350 ms whenever [count] changes.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  static const _offsets = [0.0, -8.0, 8.0, -5.0, 5.0, 0.0];
  late final controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 350));

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (old.count != widget.count && !MediaQuery.disableAnimationsOf(context)) {
      controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  double _dx(double t) {
    final seg = t * (_offsets.length - 1);
    final i = seg.floor().clamp(0, _offsets.length - 2).toInt();
    return _lerp(_offsets[i], _offsets[i + 1], seg - i);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: controller,
        builder: (context, child) =>
            Transform.translate(offset: Offset(_dx(controller.value), 0), child: child),
        child: widget.child,
      );
}
