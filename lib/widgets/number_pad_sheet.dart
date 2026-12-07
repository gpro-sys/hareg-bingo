/// Bottom sheet for marking one BINGO letter's numbers across active cartelas.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/bingo_controller.dart';
import '../l10n/l10n.dart';
import '../models/bingo_ball.dart';
import '../models/bingo_card.dart';
import '../theme/app_theme.dart';

/// Opens a sheet showing only the 15 numbers belonging to [letter] so players
/// can mark or unmark them across all active cartelas.
Future<void> showLetterNumbersSheet(
  BuildContext context, {
  required BingoController controller,
  required BingoLetter letter,
  void Function(ToggleNumberResult result)? onNumberToggled,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext context) {
      return _NumberBoardSheet(
        controller: controller,
        letter: letter,
        onNumberToggled: onNumberToggled,
      );
    },
  );
}

class _NumberBoardSheet extends StatelessWidget {
  const _NumberBoardSheet({
    required this.controller,
    required this.letter,
    this.onNumberToggled,
  });

  final BingoController controller;
  final BingoLetter letter;
  final void Function(ToggleNumberResult result)? onNumberToggled;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListenableBuilder(
        listenable: controller,
        builder: (BuildContext context, _) {
          int markedCount = 0;
          for (
            int value = poolLow(letter);
            value <= poolHigh(letter);
            value++
          ) {
            if (controller.isNumberMarkedOnAnyCard(value)) {
              markedCount++;
            }
          }

          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _SheetOrb(letter: letter),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            l10n.letterNumbersTitle(letter.label),
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.2,
                                ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            '${poolLow(letter)}–${poolHigh(letter)} · '
                            '$markedCount/15',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.done),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.quickMarkHint,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    for (
                      int value = poolLow(letter);
                      value <= poolHigh(letter);
                      value++
                    )
                      _NumberBall(
                        key: ValueKey<String>('number-ball-$value'),
                        controller: controller,
                        value: value,
                        onNumberToggled: onNumberToggled,
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Small glossy orb used in the sheet header.
class _SheetOrb extends StatelessWidget {
  const _SheetOrb({required this.letter});

  final BingoLetter letter;

  @override
  Widget build(BuildContext context) {
    final Color color = ballColor(letter);
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.35, -0.42),
          radius: 1.05,
          colors: <Color>[
            Color.alphaBlend(Colors.white.withValues(alpha: 0.6), color),
            color,
            Color.alphaBlend(Colors.black.withValues(alpha: 0.3), color),
          ],
          stops: const <double>[0, 0.58, 1],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
      ),
      alignment: Alignment.center,
      child: Text(
        letter.label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 19,
          height: 1,
        ),
      ),
    );
  }
}

class _NumberBall extends StatefulWidget {
  const _NumberBall({
    super.key,
    required this.controller,
    required this.value,
    this.onNumberToggled,
  });

  final BingoController controller;
  final int value;
  final void Function(ToggleNumberResult result)? onNumberToggled;

  @override
  State<_NumberBall> createState() => _NumberBallState();
}

class _NumberBallState extends State<_NumberBall> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool markedOnAny = widget.controller.isNumberMarkedOnAnyCard(
      widget.value,
    );
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color markColor = widget.controller.markingColor;
    final Color letterColor = ballColor(letterForValue(widget.value));
    final Color base = markedOnAny ? markColor : scheme.surfaceContainerHighest;
    final Color ink = markedOnAny
        ? AppTheme.contrastOnColor(markColor)
        : scheme.onSurface;

    return Semantics(
      button: true,
      selected: markedOnAny,
      label: '${widget.value} ${markedOnAny ? 'marked' : 'unmarked'}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () {
          HapticFeedback.selectionClick();
          SystemSound.play(SystemSoundType.click);
          final ToggleNumberResult result = widget.controller
              .toggleNumberAcrossAllCards(widget.value);
          widget.onNumberToggled?.call(result);
        },
        child: AnimatedScale(
          scale: _pressed ? 0.90 : 1.0,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: SizedBox(
            width: 54,
            height: 54,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOut,
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(-0.35, -0.42),
                      radius: 1.05,
                      colors: <Color>[
                        Color.alphaBlend(
                          Colors.white.withValues(alpha: 0.58),
                          base,
                        ),
                        base,
                        Color.alphaBlend(
                          Colors.black.withValues(alpha: 0.32),
                          base,
                        ),
                      ],
                      stops: const <double>[0, 0.58, 1],
                    ),
                    border: Border.all(
                      color: markedOnAny
                          ? Colors.white.withValues(alpha: 0.85)
                          : letterColor.withValues(alpha: 0.5),
                      width: markedOnAny ? 2 : 1.3,
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: base.withValues(alpha: 0.45),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${widget.value}',
                    style: TextStyle(
                      color: ink,
                      fontFamily: AppTheme.displayFont,
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                      height: 1,
                      shadows: <Shadow>[
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.22),
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 6,
                  left: 13,
                  child: Container(
                    width: 14,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                if (markedOnAny)
                  Positioned(
                    top: -1,
                    right: 0,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F8A4C),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.6),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 3,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
