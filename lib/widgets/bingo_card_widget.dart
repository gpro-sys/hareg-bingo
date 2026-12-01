/// Renders one 5x5 bingo card with per-cell marking and win highlights.
library;

import 'package:flutter/material.dart';

import '../models/bingo_ball.dart';
import '../models/bingo_card.dart';
import '../theme/app_theme.dart';

/// A single pre-generated cartela card.
///
/// The widget is display-only: marking goes through [onCellTap] so the controller
/// handles cross-card synchronization and persistence.
class BingoCardWidget extends StatelessWidget {
  const BingoCardWidget({
    super.key,
    required this.card,
    required this.marked,
    required this.numberFontSize,
    required this.markingColor,
    this.onCellTap,
    this.onDelete,
    this.winningCells = const <int>[],
    this.statText,
    this.cellLabel,
    this.onLetterTap,
    this.compact = false,
  });

  final BingoCard card;

  /// Currently marked cell indexes (the FREE centre included).
  final Set<int> marked;

  /// User-configurable number font size.
  final double numberFontSize;

  /// Fill colour used for marked cells.
  final Color markingColor;

  final void Function(int index)? onCellTap;

  /// When non-null a delete button is shown in the card header.
  final VoidCallback? onDelete;

  /// Cells of the completed win pattern, highlighted with a gold border.
  final List<int> winningCells;

  /// Short status badge shown in the card header.
  final String? statText;

  /// Optional label builder (defaults to `FREE`/number).
  final String Function(BingoCard card, int index)? cellLabel;

  /// Letter tap opens the letter-number bottom sheet.
  final void Function(BingoLetter letter)? onLetterTap;

  /// Uses tighter padding/chroming when multiple cards share a row.
  final bool compact;

  String _defaultLabel(BingoCard card, int index) {
    if (index == BingoCard.freeCellIndex) {
      return 'FREE';
    }
    return '${card.numbers[index]}';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final bool hasWin = winningCells.isNotEmpty;
    final double cardPadding = compact ? 7 : 10;

    return Container(
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF162227) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasWin
              ? AppTheme.winGoldBorder
              : scheme.outlineVariant.withValues(alpha: isDark ? 0.5 : 0.75),
          width: hasWin ? 2 : 1,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: hasWin
                ? AppTheme.winGoldBorder.withValues(alpha: 0.16)
                : Colors.black.withValues(alpha: isDark ? 0.22 : 0.05),
            blurRadius: hasWin ? 10 : 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _buildHeader(context, scheme, hasWin),
          SizedBox(height: compact ? 4 : 6),
          _buildLetterStrip(context, scheme),
          SizedBox(height: compact ? 3 : 5),
          AspectRatio(
            aspectRatio: 1,
            child: Column(
              children: <Widget>[
                for (int row = 0; row < 5; row++)
                  Expanded(
                    child: Row(
                      children: <Widget>[
                        for (int column = 0; column < 5; column++)
                          Expanded(
                            child: _cell(
                              context,
                              row * 5 + column,
                              column,
                              scheme,
                              isDark,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ColorScheme scheme,
    bool hasWin,
  ) {
    return SizedBox(
      height: 30,
      child: Row(
        children: <Widget>[
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  compact ? '#${card.cartelaNo}' : 'Cartela #${card.cartelaNo}',
                  maxLines: 1,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                ),
              ),
            ),
          ),
          if (statText != null) ...<Widget>[
            const SizedBox(width: 4),
            Flexible(
              flex: 2,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: hasWin
                        ? AppTheme.winGoldBorder.withValues(alpha: 0.22)
                        : scheme.surfaceContainerHighest.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(8),
                    border: hasWin
                        ? Border.all(
                            color: AppTheme.winGoldBorder.withValues(alpha: 0.8),
                          )
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (hasWin) ...<Widget>[
                        const Icon(
                          Icons.emoji_events_rounded,
                          size: 11,
                          color: AppTheme.winAccent,
                        ),
                        const SizedBox(width: 2),
                      ],
                      Text(
                        statText!,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontSize: compact ? 10 : 11,
                              fontWeight: FontWeight.w700,
                              color: hasWin
                                  ? AppTheme.winAccent
                                  : scheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          if (onDelete != null)
            IconButton(
              tooltip: 'Remove cartela ${card.cartelaNo}',
              icon: const Icon(Icons.close_rounded),
              iconSize: 18,
              color: scheme.onSurfaceVariant,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 28,
                minHeight: 28,
              ),
              style: IconButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              visualDensity: VisualDensity.compact,
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }

  Widget _buildLetterStrip(BuildContext context, ColorScheme scheme) {
    return Row(
      children: <Widget>[
        for (final BingoLetter letter in BingoLetter.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1.5),
              child: Material(
                color: ballColor(letter).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(6),
                child: InkWell(
                  onTap: onLetterTap == null ? null : () => onLetterTap!(letter),
                  borderRadius: BorderRadius.circular(6),
                  child: Semantics(
                    button: onLetterTap != null,
                    label: 'Column ${letter.label} numbers',
                    child: SizedBox(
                      height: compact ? 22 : 26,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            letter.label,
                            style: TextStyle(
                              color: ballColor(letter),
                              fontWeight: FontWeight.w900,
                              fontSize: compact ? 13 : 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _cell(
    BuildContext context,
    int index,
    int column,
    ColorScheme scheme,
    bool isDark,
  ) {
    final bool isFree = index == BingoCard.freeCellIndex;
    final bool isMarked = marked.contains(index);
    final bool isWinner = winningCells.contains(index);
    final String label =
        cellLabel?.call(card, index) ?? _defaultLabel(card, index);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color cellFill = isMarked
        ? (isFree ? scheme.primary.withValues(alpha: 0.16) : markingColor)
        : (isDark
            ? const Color(0xFF1E2D33)
            : const Color(0xFFF3F6F4));
    final Color textColor = isFree
        ? scheme.primary
        : isMarked
            ? AppTheme.contrastOnColor(markingColor)
            : scheme.onSurface;
    final BingoLetter letter = BingoLetter.values[column];

    return Padding(
      padding: EdgeInsets.all(compact ? 1.5 : 2.5),
      child: Semantics(
        button: !isFree && onCellTap != null,
        selected: isMarked,
        label: isFree
            ? 'Cartela ${card.cartelaNo}, Free space'
            : 'Cartela ${card.cartelaNo}, ${letter.label} $label, '
                '${isMarked ? 'marked' : 'unmarked'}',
        child: AnimatedContainer(
          duration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: cellFill,
            borderRadius: BorderRadius.circular(compact ? 6 : 8),
            border: Border.all(
              color: isWinner
                  ? AppTheme.winGoldBorder
                  : isFree
                      ? scheme.primary.withValues(alpha: 0.45)
                      : isMarked
                          ? markingColor.withValues(alpha: 0.9)
                          : scheme.outlineVariant.withValues(alpha: 0.55),
              width: isWinner ? 2.2 : 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(compact ? 6 : 8),
            child: InkWell(
              onTap: isFree || onCellTap == null ? null : () => onCellTap!(index),
              borderRadius: BorderRadius.circular(compact ? 6 : 8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: isFree
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.star_rounded,
                                size: compact ? 13 : 16,
                                color: scheme.primary,
                              ),
                              Text(
                                label,
                                style: TextStyle(
                                  fontSize: compact ? 8 : 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: scheme.primary,
                                  height: 1.0,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            label,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: numberFontSize,
                              fontWeight:
                                  isMarked ? FontWeight.w800 : FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
