/// Bottom sheet for marking numbers across all active cartelas.
library;

import 'package:flutter/material.dart';

import '../controllers/bingo_controller.dart';
import '../l10n/l10n.dart';
import '../models/bingo_ball.dart';
import '../models/bingo_card.dart';
import '../theme/app_theme.dart';

/// Opens a full 1–75 BINGO board sheet so players can quickly mark or unmark
/// any number across all active cartelas.
Future<void> showQuickNumberBoardSheet(
  BuildContext context, {
  required BingoController controller,
  void Function(ToggleNumberResult result)? onNumberToggled,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext context) {
      return _NumberBoardSheet(
        controller: controller,
        onNumberToggled: onNumberToggled,
      );
    },
  );
}

class _NumberBoardSheet extends StatelessWidget {
  const _NumberBoardSheet({
    required this.controller,
    this.onNumberToggled,
  });

  final BingoController controller;
  final void Function(ToggleNumberResult result)? onNumberToggled;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.78;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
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
                      Expanded(
                        child: Text(
                          l10n.quickMarkTitle,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.done),
                      ),
                    ],
                  ),
                  Text(
                    l10n.quickMarkHint,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          for (final BingoLetter letter
                              in BingoLetter.values) ...<Widget>[
                            _LetterSection(
                              controller: controller,
                              letter: letter,
                              onNumberToggled: onNumberToggled,
                            ),
                            if (letter != BingoLetter.values.last)
                              const SizedBox(height: 14),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LetterSection extends StatelessWidget {
  const _LetterSection({
    required this.controller,
    required this.letter,
    this.onNumberToggled,
  });

  final BingoController controller;
  final BingoLetter letter;
  final void Function(ToggleNumberResult result)? onNumberToggled;

  @override
  Widget build(BuildContext context) {
    final Color letterColor = ballColor(letter);
    final List<int> numbers = <int>[
      for (int i = 0; i < 15; i++) poolLow(letter) + i,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            CircleAvatar(
              radius: 13,
              backgroundColor: letterColor,
              child: Text(
                letter.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${poolLow(letter)}–${poolHigh(letter)}',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final int value in numbers)
              _NumberChip(
                controller: controller,
                value: value,
                onNumberToggled: onNumberToggled,
              ),
          ],
        ),
      ],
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
        final ToggleNumberResult result = controller
            .toggleNumberAcrossAllCards(value);
        onNumberToggled?.call(result);
      },
    );
  }
}
