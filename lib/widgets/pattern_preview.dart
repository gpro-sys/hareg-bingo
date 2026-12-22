/// Small 5x5 thumbnail of a win pattern for pickers and labels.
library;

import 'package:flutter/material.dart';

import '../logic/game_engine.dart';

/// Renders the canonical winning cells of [mode] as a compact 5x5 board.
class GamePatternPreview extends StatelessWidget {
  const GamePatternPreview({
    super.key,
    required this.mode,
    this.size = 38,
  });

  final GameMode mode;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          key: ValueKey<String>('pattern-preview-${mode.name}'),
          painter: _GamePatternPreviewPainter(
            highlighted: GameEngine.previewCells(mode).toSet(),
            highlightColor: scheme.primary,
            cellColor: scheme.outlineVariant.withValues(alpha: 0.5),
            freeColor: scheme.primary.withValues(alpha: 0.38),
          ),
        ),
      ),
    );
  }
}

class _GamePatternPreviewPainter extends CustomPainter {
  const _GamePatternPreviewPainter({
    required this.highlighted,
    required this.highlightColor,
    required this.cellColor,
    required this.freeColor,
  });

  static const int _gridSize = 5;
  static const int _freeIndex = 12;

  final Set<int> highlighted;
  final Color highlightColor;
  final Color cellColor;
  final Color freeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double padding = size.shortestSide * 0.06;
    final double gap = size.shortestSide * 0.055;
    final double cell =
        (size.shortestSide - padding * 2 - gap * (_gridSize - 1)) / _gridSize;
    final Radius radius = Radius.circular(cell * 0.22);
    final Paint paint = Paint();

    for (int index = 0; index < _gridSize * _gridSize; index++) {
      final int row = index ~/ _gridSize;
      final int col = index % _gridSize;
      final bool active = highlighted.contains(index);
      final bool isFree = index == _freeIndex;
      final Rect rect = Rect.fromLTWH(
        padding + col * (cell + gap),
        padding + row * (cell + gap),
        cell,
        cell,
      );

      paint.color = active
          ? highlightColor
          : isFree
          ? freeColor
          : cellColor;
      canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), paint);

      if (isFree && !active) {
        paint.color = highlightColor.withValues(alpha: 0.8);
        canvas.drawCircle(rect.center, cell * 0.14, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_GamePatternPreviewPainter oldDelegate) {
    return oldDelegate.highlighted != highlighted ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.cellColor != cellColor ||
        oldDelegate.freeColor != freeColor;
  }
}
