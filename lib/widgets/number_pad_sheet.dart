/// Bottom sheet for marking one BINGO letter's numbers across active cartelas.
library;

import 'package:flutter/material.dart';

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
    final Color letterColor = ballColor(letter);

    return SafeArea(
      child: ListenableBuilder(
        listenable: controller,
        builder: (BuildContext context, _) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: letterColor,
                      child: Text(
                        letter.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            l10n.letterNumbersTitle(letter.label),
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '${poolLow(letter)}–${poolHigh(letter)}',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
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
                const SizedBox(height: 4),
                Text(
                  l10n.quickMarkHint,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (
                      int value = poolLow(letter);
                      value <= poolHigh(letter);
                      value++
                    )
                      _NumberChip(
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

class _NumberChip extends StatelessWidget {
  const _NumberChip({
    required this.controller,
    required this.value,
    this.onNumberToggled,
  });

  final BingoController controller;
  final int value;
  final void Function(ToggleNumberResult result)? onNumberToggled;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool markedOnAny = controller.isNumberMarkedOnAnyCard(value);
    final Color markColor = controller.markingColor;

    return FilterChip(
      label: Text(
        '$value',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: markedOnAny
              ? AppTheme.contrastOnColor(markColor)
              : scheme.onSurface,
        ),
      ),
      selected: markedOnAny,
      showCheckmark: true,
      checkmarkColor: AppTheme.contrastOnColor(markColor),
      selectedColor: markColor,
      onSelected: (_) {
        final ToggleNumberResult result = controller.toggleNumberAcrossAllCards(
          value,
        );
        onNumberToggled?.call(result);
      },
    );
  }
}
