import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../db.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import 'learn_effects.dart';

/// Leafs through [cards] without asking anything; a tap turns the card.
class BrowseScreen extends StatefulWidget {
  const BrowseScreen({
    super.key,
    required this.cards,
    required this.deckName,
    required this.germanFront,
    required this.onExit,
  }) : assert(cards.length > 0);

  final List<VocabCard> cards;
  final String deckName;
  final bool germanFront;
  final VoidCallback onExit;

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  static const _turnDuration = Duration(milliseconds: 300);

  int index = 0;
  bool turned = false;
  int leaving = 0; // -1 / 1 while the card flies out, else 0
  Timer? _timer;

  bool get _last => index == widget.cards.length - 1;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addEarlyKeyEventHandler(_onKey);
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    _timer?.cancel();
    super.dispose();
  }

  void _turn() {
    if (leaving == 0) setState(() => turned = !turned);
  }

  /// Whether there is a card to the given side: swiping left (-1) goes forward.
  bool _canSwipe(int dir) => dir < 0 ? !_last : index > 0;

  void _swipe(int dir) {
    if (leaving != 0 || !_canSwipe(dir)) return;
    setState(() => leaving = dir);
    _timer = Timer(SwipeCard.duration, () {
      setState(() {
        index -= dir;
        turned = false;
        leaving = 0;
      });
    });
  }

  /// Early, so that a focused button does not take Space or the arrows.
  KeyEventResult _onKey(KeyEvent event) {
    if (event is! KeyDownEvent || !mounted) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.space) {
      _turn();
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _swipe(-1);
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _swipe(1);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          centerTitle: true,
          leading: IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.close),
            onPressed: widget.onExit,
          ),
          title: Text(widget.deckName,
              overflow: TextOverflow.ellipsis, style: AppText.sectionTitle),
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpace.page, AppSpace.s, AppSpace.page, AppSpace.xxl),
            child: Column(children: [
              Text('${index + 1} / ${widget.cards.length}',
                  style: AppText.inter(14, FontWeight.w700)),
              const SizedBox(height: AppSpace.m),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 440),
                    child: _card(),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.l),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(AppSize.buttonLarge)),
                    onPressed: _turn,
                    icon: const Icon(Icons.flip, size: 20),
                    label: const Text('Turn'),
                  ),
                ),
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: FilledButton(
                    style: AppButtons.large,
                    onPressed: _last ? widget.onExit : () => _swipe(-1),
                    child: Text(_last ? 'Finish' : 'Next'),
                  ),
                ),
              ]),
            ]),
          ),
        ),
      );

  /// The card flips around its vertical axis. Each card has its own key, so a
  /// new one appears on its front, in the middle, without animating.
  Widget _card() => GestureDetector(
        key: ValueKey(index),
        onTap: _turn,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: turned ? 1 : 0),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : _turnDuration,
          curve: Curves.easeInOut,
          builder: (context, t, _) {
            final back = t > 0.5;
            // Past half way the other face shows, unmirrored.
            final angle = (back ? t - 1 : t) * math.pi;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(angle),
              child: SwipeCard(
                enabled: leaving == 0,
                leaving: leaving,
                canSwipe: _canSwipe,
                onSwipe: _swipe,
                child: SizedBox.expand(
                  child: Center(
                    child: SingleChildScrollView(child: _face(back)),
                  ),
                ),
              ),
            );
          },
        ),
      );

  Widget _face(bool back) {
    final card = widget.cards[index];
    if (widget.germanFront != back) {
      return Text(card.german,
          textAlign: TextAlign.center,
          style: AppText.inter(
              card.german.length > 24 ? 26 : 36, FontWeight.w700));
    }
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(card.hanzi,
          textAlign: TextAlign.center,
          style: AppText.hanzi(card.hanzi.length > 4 ? 48 : 80, serif: true)
              .copyWith(height: 1.15)),
      const SizedBox(height: AppSpace.l),
      Text(card.pinyin,
          textAlign: TextAlign.center,
          style: AppText.inter(26, FontWeight.w500, color: AppColors.muted)),
    ]);
  }
}
