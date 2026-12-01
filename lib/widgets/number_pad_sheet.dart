/// Bottom sheets for marking numbers across all active cartelas.
library;

import 'package:flutter/material.dart';

import '../controllers/bingo_controller.dart';
import '../models/bingo_ball.dart';
import '../models/bingo_card.dart';
import '../theme/app_theme.dart';

/// Opens a bottom sheet showing the 15 numbers for a single [BingoLetter].
Future<void> showLetterNumbersSheet(
  BuildContext context, {
  required BingoController controller,
  required BingoLetter letter,
  void Function(ToggleNumberResult result)? onNumberToggled,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext context) {
      return _NumberBoardSheet(
        controller: controller,
        letters: <BingoLetter>[letter],
        title: '${letter.label} Numbers',
        onNumberToggled: onNumberToggled,
      );
    },
  );
}

/// Opens a full 1–75 BINGO board sheet so players can quickly mark or unmark
/// any called number across all active cartelas.
Future<void> showQuickNumberBoardSheet(
  BuildContext context, {
  required BingoController controller,
  void Function(ToggleNumberResult result)? onNumberToggled,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext context) {
      return _NumberBoardSheet(
        controller: controller,
        letters: BingoLetter.values,
        title: 'Quick Mark (1–75)',
        onNumberToggled: onNumberToggled,
      );
    },
  );
}

class _NumberBoardSheet extends StatelessWidget {
  const _NumberBoardSheet({
    required this.controller,
    required this.letters,
    required this.title,
    this.onNumberToggled,
  });

  final BingoController controller;
  final List<BingoLetter> letters;
  final String title;
  final void Function(ToggleNumberResult result)? onNumberToggled;

  @override
  Widget build(BuildContext context) {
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
                          title,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Done'),
                      ),
                    ],
                  ),
                  Text(
                    'Tap any number to mark or unmark it across all selected cartelas.',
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
                          for (final BingoLetter letter in letters) ...<Widget>[
                            _LetterSection(
                              controller: controller,
                              letter: letter,
                              onNumberToggled: onNumberToggled,
                            ),
                            if (letter != letters.last)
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
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color letterColor = ballColor(letter);
    final List<int> numbers = <int>[
      for (int i = 0; i < 15; i++) poolLow(letter) + i,
    ];
    final int calledInLetter =
        numbers.where(controller.calledNumbers.contains).length;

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
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            if (controller.callerModeEnabled ||
                controller.calledCount > 0) ...<Widget>[
              const SizedBox(width: 8),
              Text(
                '· $calledInLetter/15 called',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ],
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
                letter: letter,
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
    required this.letter,
    required this.value,
    this.onNumberToggled,
  });

  final BingoController controller;
  final BingoLetter letter;
  final int value;
  final void Function(ToggleNumberResult result)? onNumberToggled;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool called = controller.calledNumbers.contains(value);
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
      backgroundColor: called
          ? Color.alphaBlend(
              ballColor(letter).withValues(alpha: 0.25),
              scheme.surface,
            )
          : null,
      onSelected: (_) {
        final ToggleNumberResult result =
            controller.toggleNumberAcrossAllCards(value);
        onNumberToggled?.call(result);
      },
    );
  }
}
