/// Docked row of glossy BINGO orbs that open per-letter marking sheets.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/bingo_ball.dart';
import '../models/bingo_card.dart';
import '../theme/app_theme.dart';

/// Bottom dock with one glossy orb per BINGO letter. Tapping a letter opens
/// only that letter's numbers for cross-card marking.
class BingoLetterBar extends StatelessWidget {
  const BingoLetterBar({
    super.key,
    required this.hasCards,
    required this.onLetterTap,
    this.markedCounts = const <BingoLetter, int>{},
  });

  final bool hasCards;
  final void Function(BingoLetter letter) onLetterTap;

  /// Numbers of each letter already marked on any active cartela.
  final Map<BingoLetter, int> markedCounts;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.shelfGradient(theme.brightness),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(
          top: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.10)
                : const Color(0xFFD9CCF5),
          ),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.10),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final BingoLetter letter in BingoLetter.values)
                Expanded(
                  child: _LetterOrb(
                    letter: letter,
                    enabled: hasCards,
                    markedCount: markedCounts[letter] ?? 0,
                    onTap: () => onLetterTap(letter),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LetterOrb extends StatefulWidget {
  const _LetterOrb({
    required this.letter,
    required this.enabled,
    required this.markedCount,
    required this.onTap,
  });

  final BingoLetter letter;
  final bool enabled;
  final int markedCount;
  final VoidCallback onTap;

  @override
  State<_LetterOrb> createState() => _LetterOrbState();
}

class _LetterOrbState extends State<_LetterOrb> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final Color color = ballColor(widget.letter);
    final bool enabled = widget.enabled;
    final Color base = enabled
        ? color
        : Color.alphaBlend(color.withValues(alpha: 0.35), scheme.surface);
    final Color top = Color.alphaBlend(
      Colors.white.withValues(alpha: enabled ? 0.62 : 0.28),
      base,
    );
    final Color bottom = Color.alphaBlend(
      Colors.black.withValues(alpha: enabled ? 0.34 : 0.16),
      base,
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label:
          '${widget.letter.label} ${poolLow(widget.letter)}–${poolHigh(widget.letter)}'
          '${widget.markedCount > 0 ? ', ${widget.markedCount} marked' : ''}',
      child: GestureDetector(
        key: ValueKey<String>('letter-mark-${widget.letter.label}'),
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: () {
          HapticFeedback.selectionClick();
          SystemSound.play(SystemSoundType.click);
          widget.onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AnimatedScale(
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
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            center: const Alignment(-0.35, -0.42),
                            radius: 1.05,
                            colors: <Color>[top, base, bottom],
                            stops: const <double>[0, 0.58, 1],
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(
                              alpha: enabled ? 0.42 : 0.18,
                            ),
                            width: 1.4,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: color.withValues(
                                alpha: enabled ? 0.45 : 0.18,
                              ),
                              blurRadius: _pressed ? 6 : 12,
                              offset: Offset(0, _pressed ? 1 : 4),
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.35 : 0.14,
                              ),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                      // Specular highlight sells the glossy 3D ball.
                      Positioned(
                        top: 8,
                        left: 13,
                        child: Container(
                          width: 15,
                          height: 9,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(
                              alpha: enabled ? 0.62 : 0.28,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                      Text(
                        widget.letter.label,
                        style: TextStyle(
                          color: Colors.white.withValues(
                            alpha: enabled ? 1 : 0.7,
                          ),
                          fontFamily: AppTheme.displayFont,
                          fontWeight: FontWeight.w700,
                          fontSize: 24,
                          height: 1,
                          shadows: <Shadow>[
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.28),
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                      if (widget.markedCount > 0 && enabled)
                        Positioned(
                          top: -1,
                          right: 0,
                          child: Container(
                            constraints: const BoxConstraints(minWidth: 20),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: <Color>[
                                  Color(0xFFFFE07A),
                                  AppTheme.winGoldBorder,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: const Color(0xFF3B2A00),
                                width: 1.2,
                              ),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: AppTheme.winGoldBorder.withValues(
                                    alpha: 0.55,
                                  ),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${widget.markedCount}',
                              style: const TextStyle(
                                color: Color(0xFF3A2800),
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${poolLow(widget.letter)}–${poolHigh(widget.letter)}',
                maxLines: 1,
                style: TextStyle(
                  color: enabled
                      ? (isDark
                            ? Colors.white.withValues(alpha: 0.78)
                            : AppTheme.paperInkLight.withValues(alpha: 0.78))
                      : scheme.outline,
                  fontWeight: FontWeight.w700,
                  fontSize: 10.5,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
