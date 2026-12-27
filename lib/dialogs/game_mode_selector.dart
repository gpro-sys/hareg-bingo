/// Bottom sheet listing every win mode of the application.
library;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../logic/game_engine.dart';
import '../widgets/pattern_preview.dart';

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
    builder: (BuildContext context) =>
        _GameModeSelectorSheet(currentIndex: currentIndex),
  );
}

class _GameModeSelectorSheet extends StatelessWidget {
  const _GameModeSelectorSheet({required this.currentIndex});

  final int currentIndex;

  void _select(BuildContext context, int value) {
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.78;
    final List<GameMode> modes = GameMode.values;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.gameModeSheetTitle,
                  textAlign: TextAlign.left,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: modes.length + 1,
                itemBuilder: (BuildContext context, int index) {
                  if (index == 0) {
                    final bool selected = currentIndex == kNoGameMode;
                    return ListTile(
                      selected: selected,
                      leading: Icon(
                        Icons.block_outlined,
                        color: selected ? scheme.primary : scheme.outline,
                      ),
                      title: Text(l10n.noGame),
                      subtitle: Text(l10n.noGameDescription),
                      trailing: selected
                          ? Icon(Icons.check_rounded, color: scheme.primary)
                          : null,
                      onTap: () => _select(context, kNoGameMode),
                    );
                  }
                  final GameMode mode = modes[index - 1];
                  final bool selected = mode.index == currentIndex;
                  return ListTile(
                    selected: selected,
                    leading: GamePatternPreview(mode: mode),
                    title: Text(mode.localizedLabel(l10n)),
                    subtitle: Text(mode.localizedDescription(l10n)),
                    trailing: selected
                        ? Icon(Icons.check_rounded, color: scheme.primary)
                        : null,
                    onTap: () => _select(context, mode.index),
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
