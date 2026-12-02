import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../db.dart';
import '../session.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../ui/widgets.dart';
import 'learn_effects.dart';

enum _Phase { input, wrong, correct, revealed }

/// Runs a [Session]: shows one card at a time and checks the typed answer.
class LearnScreen extends StatefulWidget {
  const LearnScreen({
    super.key,
    required this.session,
    required this.onExit,
    required this.onFinished,
  });

  final Session session;
  final VoidCallback onExit;
  final ValueChanged<Session> onFinished;

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  static const _skipDistance = 90.0;

  Session get session => widget.session;
  Direction get direction => session.direction;

  final controller = TextEditingController();
  final focus = FocusNode();
  Timer? _timer;

  String? lastAttempt;
  bool hintShown = false;
  double dragX = 0;
  bool dragging = false;
  int leaving = 0; // -1 / 1 while the card flies out, else 0
  int shake = 0;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addEarlyKeyEventHandler(_onKey);
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    _timer?.cancel();
    controller.dispose();
    focus.dispose();
    super.dispose();
  }

  _Phase get _phase {
    final c = session.current;
    final result = c == null ? null : session.results[c.id];
    if (result == true) return _Phase.correct;
    if (result == false) return _Phase.revealed;
    return lastAttempt != null ? _Phase.wrong : _Phase.input;
  }

  bool get _canSkip =>
      !session.finished &&
      !session.answered &&
      session.total - session.done > 1 &&
      leaving == 0;

  void _resetCard() {
    setState(() {
      controller.clear();
      lastAttempt = null;
      hintShown = false;
      dragX = 0;
      dragging = false;
      leaving = 0;
    });
    if (!session.finished) focus.requestFocus();
  }

  void _advance() {
    _timer?.cancel();
    session.advance();
    _resetCard();
  }

  void _skip(int dir) {
    if (!_canSkip) {
      setState(() {
        dragX = 0;
        dragging = false;
      });
      return;
    }
    setState(() {
      leaving = dir;
      dragging = false;
      dragX = dir * 480.0;
    });
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 230), () {
      session.skip();
      _resetCard();
    });
  }

  void _submit() {
    if (session.current == null || leaving != 0) return;
    final phase = _phase;
    if (phase == _Phase.correct) return;
    if (phase == _Phase.revealed) return _advance();

    final text = controller.text.trim();
    if (phase == _Phase.wrong && (text.isEmpty || text == lastAttempt)) {
      setState(session.reveal);
      return;
    }
    if (text.isEmpty) return;

    if (session.submit(text)) {
      setState(() {});
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 1200), _advance);
    } else {
      setState(() {
        lastAttempt = text;
        shake++;
      });
    }
  }

  /// Runs before the focused text field sees the key, which would otherwise
  /// swallow Enter (no input connection on desktop) and the arrows (caret).
  /// Enter moves on once the answer is revealed; the arrows swipe the card
  /// away while the answer box is empty, so they still move the caret in a typed answer.
  KeyEventResult _onKey(KeyEvent event) {
    if (event is! KeyDownEvent || !mounted) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter && _phase == _Phase.revealed && leaving == 0) {
      _advance();
      return KeyEventResult.handled;
    }
    if ((key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.arrowRight) &&
        _canSkip &&
        controller.text.isEmpty) {
      _skip(key == LogicalKeyboardKey.arrowRight ? 1 : -1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  String get _buttonLabel => switch (_phase) {
        _Phase.input => 'Check',
        _Phase.wrong => controller.text.trim().isEmpty ||
                controller.text.trim() == lastAttempt
            ? 'Show answer'
            : 'Check',
        _Phase.correct => 'Correct',
        _Phase.revealed =>
          session.total - session.done == 0 ? 'Finish' : 'Next card',
      };

  /// Latin text is Inter, hanzi is Noto Sans SC.
  TextStyle _valueStyle(Lang l, double size, FontWeight weight) => l == Lang.hanzi
      ? AppText.hanzi(size, weight: weight)
      : AppText.inter(size, weight);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        leading: IconButton(
          tooltip: 'End session',
          icon: const Icon(Icons.close),
          onPressed: widget.onExit,
        ),
        title: _DirectionPill(direction.label),
        actions: [
          if (_canSkip)
            TextButton.icon(
              onPressed: () => _skip(-1),
              icon: const Icon(Icons.fast_forward, size: 20),
              iconAlignment: IconAlignment.end,
              label: const Text('Skip'),
            ),
          const SizedBox(width: AppSpace.xs),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, box) {
            // Fills the screen up to the prototype's 600; scrolls when shorter.
            final cardHeight =
                math.max(460.0, math.min(600.0, box.maxHeight - 120));
            return SingleChildScrollView(
              child: Column(children: [
                const SizedBox(height: AppSpace.s),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
                  child: SizedBox(height: cardHeight, child: _card()),
                ),
                _stats(),
              ]),
            );
          },
        ),
      ),
    );
  }

  // ---- Card ----------------------------------------------------------------

  Widget _card() {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final duration = dragging || reduced
        ? Duration.zero
        : const Duration(milliseconds: 230);
    final phase = _phase;
    final opacity = leaving != 0
        ? 0.0
        : math.max(0.5, 1 - dragX.abs() / 700);

    return GestureDetector(
      onHorizontalDragStart:
          _canSkip ? (_) => setState(() => dragging = true) : null,
      onHorizontalDragUpdate: (d) {
        if (dragging) setState(() => dragX += d.delta.dx);
      },
      onHorizontalDragEnd: (_) {
        if (!dragging) return;
        if (dragX.abs() > _skipDistance) {
          _skip(dragX > 0 ? 1 : -1);
        } else {
          setState(() {
            dragX = 0;
            dragging = false;
          });
        }
      },
      onHorizontalDragCancel: () {
        if (dragging) {
          setState(() {
            dragX = 0;
            dragging = false;
          });
        }
      },
      child: AnimatedOpacity(
        opacity: opacity,
        duration: duration,
        child: AnimatedContainer(
          key: const Key('card'),
          duration: duration,
          curve: Curves.ease,
          transformAlignment: Alignment.center,
          transform: Matrix4.translationValues(dragX, 0, 0)
            ..rotateZ(dragX / 22 * math.pi / 180),
          padding: const EdgeInsets.all(AppSpace.xxl),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.learnCard),
            boxShadow: const [AppShadow.learnCard],
          ),
          child: Stack(children: [
            session.finished ? _finished() : _active(phase),
            if (phase == _Phase.correct && !reduced)
              Positioned.fill(child: Burst(key: ValueKey(session.current!.id))),
          ]),
        ),
      ),
    );
  }

  Widget _finished() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ResultBadge(right: true, size: 80),
            const SizedBox(height: AppSpace.s14),
            Text('Session complete', style: AppText.inter(26, FontWeight.w700)),
            const SizedBox(height: AppSpace.s14),
            Text('${session.done} of ${session.total} cards done',
                style: AppText.inter(16, FontWeight.w400, color: AppColors.muted)),
            const SizedBox(height: AppSpace.xl),
            FilledButton(
              style: AppButtons.large.merge(FilledButton.styleFrom(
                  minimumSize: const Size(0, AppSize.buttonLarge),
                  padding: const EdgeInsets.symmetric(horizontal: 32))),
              onPressed: () => widget.onFinished(session),
              child: const Text('View summary'),
            ),
          ],
        ),
      );

  Widget _active(_Phase phase) {
    final card = session.current!;
    final prompt = field(card, direction.from);
    return Column(children: [
      Expanded(
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Translate into ${direction.to.label}',
                style: AppText.bodySecondary),
            const SizedBox(height: AppSpace.s14),
            Text(prompt,
                textAlign: TextAlign.center,
                style: _promptStyle(direction.from, prompt)),
          ]),
        ),
      ),
      SizedBox(
        height: 84,
        child: Center(child: _hint(card, phase)),
      ),
      Shake(count: shake, child: _answerField(phase)),
      const SizedBox(height: AppSpace.s),
      Semantics(
        liveRegion: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Center(child: _feedback(card, phase)),
        ),
      ),
      const SizedBox(height: AppSpace.s),
      FilledButton(
        style: phase == _Phase.correct
            ? AppButtons.large.merge(FilledButton.styleFrom(
                backgroundColor: AppColors.success,
                disabledBackgroundColor: AppColors.success,
                disabledForegroundColor: Colors.white))
            : AppButtons.large,
        onPressed: phase == _Phase.correct ? null : _submit,
        child: Text(_buttonLabel),
      ),
    ]);
  }

  TextStyle _promptStyle(Lang from, String text) {
    if (from == Lang.hanzi) {
      return AppText.hanzi(80, serif: true, letterSpacing: 3.2)
          .copyWith(height: 1.1);
    }
    final size = text.length > 11 ? 32.0 : (from == Lang.pinyin ? 48.0 : 40.0);
    return AppText.inter(size, FontWeight.w700, letterSpacing: -0.01 * size)
        .copyWith(height: 1.1);
  }

  Widget _hint(VocabCard card, _Phase phase) {
    if (hintShown) {
      return Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Hint · ${direction.hint.label}'.toUpperCase(),
            style: AppText.labelCaps),
        const SizedBox(height: 2),
        Text(field(card, direction.hint),
            textAlign: TextAlign.center,
            style: _valueStyle(direction.hint, 24, FontWeight.w500)),
      ]);
    }
    if (phase == _Phase.input || phase == _Phase.wrong) {
      return DashedBorder(
        radius: AppRadius.pill,
        color: AppColors.dashedStrong,
        width: 1.5,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => setState(() => hintShown = true),
            child: SizedBox(
              height: AppSize.touch,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.lightbulb_outline,
                      size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: AppSpace.s),
                  Text('Show hint',
                      style: AppText.inter(14, FontWeight.w600,
                          color: AppColors.textSecondary)),
                ]),
              ),
            ),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _answerField(_Phase phase) {
    final (border, fill) = switch (phase) {
      _Phase.wrong || _Phase.revealed => (AppColors.error, AppColors.errorField),
      _Phase.correct => (AppColors.success, AppColors.successField),
      _Phase.input => (AppColors.inputBorder, AppColors.surface),
    };
    OutlineInputBorder outline(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.buttonLarge),
          borderSide: BorderSide(color: c, width: 2),
        );
    return TextField(
      controller: controller,
      focusNode: focus,
      autofocus: true,
      autocorrect: false,
      readOnly: phase == _Phase.correct || phase == _Phase.revealed,
      textAlign: TextAlign.center,
      textInputAction: TextInputAction.done,
      style: _valueStyle(direction.to, 24, FontWeight.w500),
      onChanged: (_) => setState(() {}),
      onEditingComplete: _submit,
      decoration: InputDecoration(
        hintText: 'Type the ${direction.to.label}…',
        hintStyle: _valueStyle(direction.to, 24, FontWeight.w400)
            .copyWith(color: AppColors.placeholder),
        fillColor: fill,
        constraints: const BoxConstraints(minHeight: 64),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
        border: outline(border),
        enabledBorder: outline(border),
        focusedBorder: outline(phase == _Phase.input ? AppColors.primary : border),
      ),
    );
  }

  Widget _feedback(VocabCard card, _Phase phase) => switch (phase) {
        _Phase.input => const SizedBox.shrink(),
        _Phase.wrong => Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.error_outline, size: 20, color: AppColors.errorText),
            const SizedBox(width: AppSpace.s),
            Flexible(
              child: Text(
                'Not quite. Rethink it, or press the button again to reveal the answer.',
                textAlign: TextAlign.center,
                style: AppText.inter(15, FontWeight.w500, color: AppColors.errorText)
                    .copyWith(height: 1.35),
              ),
            ),
          ]),
        _Phase.revealed => Column(mainAxisSize: MainAxisSize.min, children: [
            Text('ANSWER', style: AppText.labelCaps),
            const SizedBox(height: 2),
            Text(field(card, direction.to),
                textAlign: TextAlign.center,
                style: _valueStyle(direction.to, 28, FontWeight.w700)),
          ]),
        _Phase.correct => Text('Correct!',
            style: AppText.inter(20, FontWeight.w700, color: AppColors.successText)),
      };

  // ---- Progress ----------------------------------------------------------------

  Widget _stats() => Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
        child: Column(children: [
          Row(children: [
            Expanded(
              child: Text(session.deckName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.inter(14, FontWeight.w500, color: AppColors.muted)),
            ),
            Text('${session.done} / ${session.total} cards',
                style: AppText.inter(14, FontWeight.w700)),
          ]),
          const SizedBox(height: AppSpace.s10),
          TweenAnimationBuilder<double>(
            tween: Tween(end: session.done / session.total),
            duration: const Duration(milliseconds: 300),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              semanticsLabel: 'Session progress',
            ),
          ),
        ]),
      );
}

class _DirectionPill extends StatelessWidget {
  const _DirectionPill(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadius.cardSmall),
        ),
        child: Text(label, style: AppText.inter(13, FontWeight.w600)),
      );
}
