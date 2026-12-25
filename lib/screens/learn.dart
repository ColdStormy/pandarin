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

enum _End { finish, abort }

/// Runs a [Session]: shows one card at a time and checks the typed answer.
class LearnScreen extends StatefulWidget {
  const LearnScreen({
    super.key,
    required this.session,
    required this.onExit,
    required this.onFinished,
    required this.onResult,
  });

  final Session session;
  final VoidCallback onExit;
  final ValueChanged<Session> onFinished;

  /// Called once a card is answered or revealed, and on every skip.
  final void Function(int cardId, bool correct) onResult;

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  Session get session => widget.session;
  Direction get direction => session.direction;

  final controller = TextEditingController();
  final focus = FocusNode();
  Timer? _timer;

  String? lastAttempt;
  bool hintShown = false;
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
      session.remaining > 1 &&
      leaving == 0;

  void _resetCard() {
    setState(() {
      controller.clear();
      lastAttempt = null;
      hintShown = false;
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
    if (!_canSkip) return;
    setState(() => leaving = dir);
    _timer?.cancel();
    _timer = Timer(SwipeCard.duration, () {
      final id = session.current!.id;
      if (session.skip()) widget.onResult(id, false);
      _resetCard();
    });
  }

  /// Asks how to end a session that still shows a card; cancelling resumes it.
  Future<void> _end() async {
    if (session.finished) return widget.onExit();
    if (leaving != 0) return; // the skip lands first
    _timer?.cancel(); // no auto-advance behind the dialog
    final choice = await showAppDialog<_End>(
        context, _EndDialog(done: session.done, total: session.total));
    if (!mounted) return;
    switch (choice) {
      case _End.finish:
        widget.onFinished(session);
      case _End.abort:
        widget.onExit();
      case null:
        if (_phase == _Phase.correct) {
          _advance();
        } else {
          focus.requestFocus();
        }
    }
  }

  /// Gives up on the current card and shows its answer.
  void _reveal() {
    if (session.current == null || session.answered || leaving != 0) return;
    final id = session.current!.id;
    setState(session.reveal);
    widget.onResult(id, false);
  }

  void _submit() {
    if (session.current == null || leaving != 0) return;
    final phase = _phase;
    if (phase == _Phase.correct) return;
    if (phase == _Phase.revealed) return _advance();

    final id = session.current!.id;
    final text = controller.text.trim();
    if (phase == _Phase.wrong && (text.isEmpty || text == lastAttempt)) {
      return _reveal();
    }
    if (text.isEmpty) return;

    if (session.submit(text)) {
      widget.onResult(id, true);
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
    // Keys belong to the dialog while one is open.
    if (event is! KeyDownEvent ||
        !mounted ||
        ModalRoute.of(context)?.isCurrent == false) {
      return KeyEventResult.ignored;
    }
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
          session.remaining == 0 ? 'Finish' : 'Next card',
      };

  @override
  Widget build(BuildContext context) {
    // The system's back gesture asks the same as the close button.
    return PopScope(
      canPop: session.finished,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _end();
      },
      child: _screen(),
    );
  }

  Widget _screen() {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        leading: IconButton(
          tooltip: 'End session',
          icon: const Icon(Icons.close),
          onPressed: _end,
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
    final phase = _phase;
    return SwipeCard(
      enabled: _canSkip,
      leaving: leaving,
      onSwipe: _skip,
      child: Stack(children: [
        session.finished ? _finished() : _active(phase),
        if (phase == _Phase.correct && !MediaQuery.disableAnimationsOf(context))
          Positioned.fill(child: Burst(key: ValueKey(session.current!.id))),
      ]),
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
      // Tapping the revealed hint hides it again.
      return Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.cardSmall),
          onTap: () => setState(() => hintShown = false),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.l, vertical: AppSpace.s),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Hint · ${direction.hint.label}'.toUpperCase(),
                  style: AppText.labelCaps),
              const SizedBox(height: 2),
              Text(field(card, direction.hint),
                  textAlign: TextAlign.center,
                  style: AppText.forLang(direction.hint, 24, FontWeight.w500)),
            ]),
          ),
        ),
      );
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
    // Revealed without a try: there is no wrong answer to mark.
    final gaveUp = phase == _Phase.revealed && lastAttempt == null;
    final (border, fill) = switch (phase) {
      _Phase.revealed when gaveUp => (AppColors.inputBorder, AppColors.surface),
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
      style: AppText.forLang(direction.to, 24, FontWeight.w500),
      onChanged: (_) => setState(() {}),
      onEditingComplete: _submit,
      decoration: InputDecoration(
        hintText: gaveUp ? null : 'Type the ${direction.to.label}…',
        hintStyle: AppText.forLang(direction.to, 24, FontWeight.w400)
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
        _Phase.input => controller.text.trim().isEmpty
            ? TextButton(
                onPressed: _reveal,
                style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    minimumSize: const Size(0, AppSize.touch)),
                child: const Text('I don\'t know · show answer'),
              )
            : const SizedBox.shrink(),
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
                style: AppText.forLang(direction.to, 28, FontWeight.w700)),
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

class _EndDialog extends StatelessWidget {
  const _EndDialog({required this.done, required this.total});

  final int done, total;

  @override
  Widget build(BuildContext context) => Dialog(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('End session?', style: AppText.pageTitle),
              const SizedBox(height: AppSpace.s14),
              Text(
                done == 0
                    ? 'No cards done yet, so there is nothing to summarise.'
                    : '$done of $total cards done. Finish to see how they went.',
                style: AppText.body
                    .copyWith(height: 1.45, color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpace.xl),
              FilledButton(
                onPressed: done == 0
                    ? null
                    : () => Navigator.pop(context, _End.finish),
                child: const Text('Finish session'),
              ),
              const SizedBox(height: AppSpace.s10),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.errorText),
                onPressed: () => Navigator.pop(context, _End.abort),
                child: const Text('Abort session'),
              ),
              const SizedBox(height: AppSpace.s),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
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
