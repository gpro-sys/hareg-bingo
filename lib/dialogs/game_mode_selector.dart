/// Bottom sheet listing every win mode of the application.
library;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../logic/game_engine.dart';

/// Opens the game-type sheet and pops with the set of selected pattern
/// indexes, or null when dismissed without applying a change.
Future<Set<int>?> showGameModeSelector(
  BuildContext context, {
  required Set<int> currentIndexes,
}) {
  return showModalBottomSheet<Set<int>>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (BuildContext context) =>
        _GameModeSelectorSheet(currentIndexes: currentIndexes),
  );
}

class _GameModeSelectorSheet extends StatefulWidget {
  const _GameModeSelectorSheet({required this.currentIndexes});

  final Set<int> currentIndexes;

  @override
  State<_GameModeSelectorSheet> createState() => _GameModeSelectorSheetState();
}

class _GameModeSelectorSheetState extends State<_GameModeSelectorSheet> {
  late final Set<int> _working = <int>{...widget.currentIndexes};

  void _toggle(int index, bool selected) {
    setState(() {
      if (selected) {
        _working.add(index);
      } else {
        _working.remove(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.82;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(
                l10n.gameModeSheetTitle,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.gameModeMultiHint,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: <Widget>[
                  CheckboxListTile(
                    value: _working.isEmpty,
                    controlAffinity: ListTileControlAffinity.leading,
                    secondary: Icon(
                      Icons.block_outlined,
                      color: _working.isEmpty ? scheme.primary : scheme.outline,
                    ),
                    title: Text(l10n.noGame),
                    subtitle: Text(l10n.noGameDescription),
                    onChanged: (_) => setState(_working.clear),
                  ),
                  const Divider(height: 1),
                  for (int index = 0; index < GameMode.values.length; index++)
                    CheckboxListTile(
                      value: _working.contains(index),
                      controlAffinity: ListTileControlAffinity.leading,
                      secondary: Icon(
                        Icons.emoji_events_outlined,
                        color: _working.contains(index)
                            ? scheme.primary
                            : scheme.outline,
                      ),
                      title: Text(GameMode.values[index].localizedLabel(l10n)),
                      subtitle: Text(
                        GameMode.values[index].localizedDescription(l10n),
                      ),
                      onChanged: (bool? selected) =>
                          _toggle(index, selected ?? false),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          Navigator.of(context).pop(<int>{..._working}),
                      child: Text(l10n.apply),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
