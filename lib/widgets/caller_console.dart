/// Player-first bottom dock with Add Cards, New Round.
library;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// Docked bottom bar with player controls.
class PlayerBottomBar extends StatelessWidget {
  const PlayerBottomBar({
    super.key,
    required this.hasCards,
    required this.hasRoundProgress,
    required this.onAddCards,
    required this.onQuickMark,
    required this.onResetRound,
  });

  final bool hasCards;
  final bool hasRoundProgress;
  final VoidCallback onAddCards;
  final VoidCallback onQuickMark;
  final VoidCallback onResetRound;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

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
        child: AnimatedSize(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: _buildPlayerDock(context),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerDock(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: FilledButton.icon(
            onPressed: onAddCards,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(l10n.addCardsShort, maxLines: 1),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton.tonalIcon(
            onPressed: hasCards ? onQuickMark : null,
            icon: const Icon(Icons.dialpad_rounded, size: 18),
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(l10n.markNumberShort, maxLines: 1),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: hasRoundProgress ? onResetRound : null,
            icon: const Icon(Icons.restart_alt_rounded, size: 18),
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(l10n.newRoundShort, maxLines: 1),
            ),
          ),
        ),
      ],
    );
  }
}
