/// Docked row of colored BINGO letters that open per-letter marking sheets.
library;

import 'package:flutter/material.dart';

import '../models/bingo_ball.dart';
import '../models/bingo_card.dart';

/// Bottom dock with one circular button per BINGO letter. Tapping a letter
/// opens only that letter's numbers for cross-card marking.
class BingoLetterBar extends StatelessWidget {
  const BingoLetterBar({
    super.key,
    required this.hasCards,
    required this.onLetterTap,
  });

  final bool hasCards;
  final void Function(BingoLetter letter) onLetterTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    return Material(
      elevation: 10,
      color: isDark ? const Color(0xFF131F24) : Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Row(
            children: <Widget>[
              for (final BingoLetter letter in BingoLetter.values)
                Expanded(
                  child: _LetterButton(
                    letter: letter,
                    enabled: hasCards,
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

class _LetterButton extends StatelessWidget {
  const _LetterButton({
    required this.letter,
    required this.enabled,
    required this.onTap,
  });

  final BingoLetter letter;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = ballColor(letter);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color background = enabled ? color : color.withValues(alpha: 0.35);

    return Semantics(
      button: true,
      label: '${letter.label} ${poolLow(letter)}–${poolHigh(letter)}',
      child: InkResponse(
        key: ValueKey<String>('letter-mark-${letter.label}'),
        onTap: onTap,
        radius: 30,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: background,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  letter.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${poolLow(letter)}–${poolHigh(letter)}',
                maxLines: 1,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: enabled ? scheme.onSurfaceVariant : scheme.outline,
                  fontWeight: FontWeight.w600,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
