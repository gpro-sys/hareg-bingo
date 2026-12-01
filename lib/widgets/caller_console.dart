/// Bottom dock supporting player-first controls and optional Caller Mode.
library;

import 'package:flutter/material.dart';

import '../models/bingo_ball.dart';
import 'ball_widget.dart';

/// Docked bottom bar with player controls by default and an expandable
/// 75-ball caller console when [callerModeEnabled] is true.
class PlayerBottomBar extends StatelessWidget {
  const PlayerBottomBar({
    super.key,
    required this.callerModeEnabled,
    required this.hasCards,
    required this.hasRoundProgress,
    required this.currentBall,
    required this.recentBalls,
    required this.calledCount,
    required this.onAddCards,
    required this.onQuickMark,
    required this.onResetRound,
    required this.onCallNext,
    required this.onUndoCall,
  });

  final bool callerModeEnabled;
  final bool hasCards;
  final bool hasRoundProgress;
  final BingoBall? currentBall;
  final List<BingoBall> recentBalls;
  final int calledCount;
  final VoidCallback onAddCards;
  final VoidCallback onQuickMark;
  final VoidCallback onResetRound;
  final VoidCallback onCallNext;
  final VoidCallback onUndoCall;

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
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: SafeArea(
        top: false,
        child: AnimatedSize(
          duration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: callerModeEnabled
                ? _buildCallerDock(context, scheme)
                : _buildPlayerDock(context),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerDock(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: FilledButton.icon(
            onPressed: onAddCards,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('Add Cards', maxLines: 1),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton.tonalIcon(
            onPressed: hasCards ? onQuickMark : null,
            icon: const Icon(Icons.dialpad_rounded, size: 18),
            label: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('Mark #', maxLines: 1),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: hasRoundProgress ? onResetRound : null,
            icon: const Icon(Icons.restart_alt_rounded, size: 18),
            label: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('New Round', maxLines: 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCallerDock(BuildContext context, ColorScheme scheme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            currentBall != null
                ? BingoBallWidget(ball: currentBall!, size: 58)
                : const BingoBallPlaceholder(size: 58),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Called $calledCount / 75',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 34,
                    child: _recentBallRow(context, scheme),
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Add bingo card(s)',
              onPressed: onAddCards,
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.restart_alt_rounded, size: 18),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('New Round', maxLines: 1),
                ),
                onPressed: hasRoundProgress ? onResetRound : null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.undo_rounded, size: 18),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Undo', maxLines: 1),
                ),
                onPressed: calledCount > 0 ? onUndoCall : null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(Icons.casino_rounded, size: 18),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Call', maxLines: 1),
                ),
                onPressed: calledCount < 75 ? onCallNext : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _recentBallRow(BuildContext context, ColorScheme scheme) {
    if (recentBalls.isEmpty) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'No balls called yet',
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: scheme.outline),
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      child: Row(
        children: <Widget>[
          for (final BingoBall ball in recentBalls)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: BingoBallWidget(
                ball: ball,
                size: 32,
                showLetter: false,
              ),
            ),
        ],
      ),
    );
  }
}
