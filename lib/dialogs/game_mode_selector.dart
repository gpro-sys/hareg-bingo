/// Bottom sheet listing every win mode of the application.
library;

import 'package:flutter/material.dart';

import '../logic/game_engine.dart';

/// Sentinel for the `No game` state in the selector result.
const int kNoGameMode = -1;

/// Opens the game-type sheet and pops with:
/// * an index into [GameMode.values], or
/// * [kNoGameMode] when the user chooses `No game`, or
/// * null when dismissed without a selection (no change).
Future<int?> showGameModeSelector(
  BuildContext context, {
  required int currentIndex,
}) {
  return showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (BuildContext context) => _GameModeSelectorSheet(
      currentIndex: currentIndex,
    ),
  );
}

class _GameModeSelectorSheet extends StatelessWidget {
  const _GameModeSelectorSheet({required this.currentIndex});

  final int currentIndex;

  void _select(BuildContext context, int value) {
    Navigator.of(context).pop(value);
  }

  String _descriptionFor(GameMode mode) => switch (mode) {
        GameMode.horizontalAny => 'Any complete 5-cell row',
        GameMode.horizontalTouchingFree => 'Middle row through the FREE centre',
        GameMode.horizontalNotTouchingFree => 'Any row except the middle row',
        GameMode.verticalAny => 'Any complete 5-cell column',
        GameMode.verticalTouchingFree => 'N column through the FREE centre',
        GameMode.verticalNotTouchingFree => 'Any column except the N column',
        GameMode.squaresAny => 'Any 2×2 block of 4 cells',
        GameMode.squaresTouchingFree => '2×2 block including the FREE centre',
        GameMode.squaresNotTouchingFree => '2×2 block without the FREE centre',
        GameMode.rectanglesAny => 'Any 3×2 or 2×3 block of 6 cells',
        GameMode.rectanglesTouchingFree =>
          '3×2 or 2×3 block including FREE',
        GameMode.rectanglesNotTouchingFree =>
          '3×2 or 2×3 block without FREE',
        GameMode.diagonal => 'Either corner-to-corner diagonal',
        GameMode.fourCorners => 'All 4 outer corner cells',
        GameMode.allLines => 'Every row and column marked',
        GameMode.fullHouse => 'All 25 cells on the cartela marked',
      };

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.78;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'Select Win Pattern',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: GameMode.values.length + 1,
                itemBuilder: (BuildContext context, int index) {
                  if (index == 0) {
                    final bool selected = currentIndex == kNoGameMode;
                    return ListTile(
                      selected: selected,
                      leading: Icon(
                        Icons.block_outlined,
                        color: selected ? scheme.primary : scheme.outline,
                      ),
                      title: const Text('No game'),
                      subtitle: const Text('Disable win detection'),
                      trailing: selected
                          ? Icon(Icons.check_rounded, color: scheme.primary)
                          : null,
                      onTap: () => _select(context, kNoGameMode),
                    );
                  }
                  final GameMode mode = GameMode.values[index - 1];
                  final bool selected = index - 1 == currentIndex;
                  return ListTile(
                    selected: selected,
                    leading: Icon(
                      Icons.emoji_events_outlined,
                      color: selected ? scheme.primary : scheme.outline,
                    ),
                    title: Text(mode.label),
                    subtitle: Text(_descriptionFor(mode)),
                    trailing: selected
                        ? Icon(Icons.check_rounded, color: scheme.primary)
                        : null,
                    onTap: () => _select(context, index - 1),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
