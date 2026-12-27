/// Renders one 5x5 bingo card with per-cell marking and win highlights.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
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
    this.compact = false,
    this.nearWin = false,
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

  /// Uses tighter padding/chroming when multiple cards share a row.
  final bool compact;

  /// Pulses a soft gold glow when the cartela is a couple of marks from a win.
  final bool nearWin;

  String _defaultLabel(BingoCard card, int index, AppLocalizations l10n) {
    if (index == BingoCard.freeCellIndex) {
      return l10n.freeCell;
    }
    return '${card.numbers[index]}';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final bool hasWin = winningCells.isNotEmpty;
    final bool pulse = nearWin && !hasWin;
    final double cardPadding = compact ? 7 : 10;
    final Color paper = AppTheme.paper(theme.brightness);
    final Color cellBase = AppTheme.paperCell(theme.brightness);
    final Color paperLine = AppTheme.paperLine(theme.brightness);

    return _GlowFrame(
      enabled: pulse,
      builder: (double t) {
        return Container(
          key: ValueKey<String>('cartela-surface-${card.cartelaNo}'),
          padding: EdgeInsets.all(cardPadding),
          decoration: BoxDecoration(
            color: paper,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasWin
                  ? AppTheme.winGoldBorder
                  : pulse
                  ? AppTheme.winGoldBorder.withValues(alpha: 0.55 + 0.35 * t)
                  : paperLine.withValues(alpha: 0.9),
              width: hasWin ? 2.2 : (pulse ? 1.8 : 1),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.10),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
              if (hasWin)
                BoxShadow(
                  color: AppTheme.winGoldBorder.withValues(alpha: 0.42),
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
              if (pulse)
                BoxShadow(
                  color: AppTheme.winGoldBorder.withValues(
                    alpha: 0.12 + 0.20 * t,
                  ),
                  blurRadius: 10 + 8 * t,
                  spreadRadius: 0.5 + 1.5 * t,
                ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _buildHeader(context, hasWin, pulse),
              SizedBox(height: compact ? 4 : 6),
              _buildLetterStrip(context),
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
                                  cellBase,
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
      },
    );
  }

  Widget _buildHeader(BuildContext context, bool hasWin, bool pulse) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Brightness brightness = Theme.of(context).brightness;
    final bool isDark = brightness == Brightness.dark;
    final Color ink = AppTheme.paperInk(brightness);
    final Color muted = AppTheme.paperMuted(brightness);
    final Color line = AppTheme.paperLine(brightness);
    final Color badgeText = hasWin || pulse
        ? (isDark ? AppTheme.winGoldBorder : const Color(0xFF7A5000))
        : muted;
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
                  compact
                      ? '${card.cartelaNo}'
                      : l10n.cartelaHeader('${card.cartelaNo}'),
                  key: ValueKey<String>('cartela-header-${card.cartelaNo}'),
                  maxLines: 1,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.2,
                    color: ink,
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: hasWin || pulse
                        ? AppTheme.winGoldBorder.withValues(
                            alpha: hasWin ? 0.26 : 0.18,
                          )
                        : line.withValues(alpha: 0.38),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: hasWin || pulse
                          ? AppTheme.winGoldBorder.withValues(
                              alpha: hasWin ? 0.95 : 0.7,
                            )
                          : line.withValues(alpha: 0.7),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (hasWin) ...<Widget>[
                        Icon(
                          Icons.emoji_events_rounded,
                          size: 11,
                          color: badgeText,
                        ),
                        const SizedBox(width: 2),
                      ] else if (pulse) ...<Widget>[
                        Icon(Icons.bolt_rounded, size: 12, color: badgeText),
                        const SizedBox(width: 1),
                      ],
                      Text(
                        statText!,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontSize: compact ? 10 : 11,
                          fontWeight: FontWeight.w800,
                          color: badgeText,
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
              tooltip: l10n.removeCartelaTooltip(card.cartelaNo),
              icon: const Icon(Icons.delete_outline_rounded),
              iconSize: 18,
              color: muted,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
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

  Widget _buildLetterStrip(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: <Widget>[
        for (final BingoLetter letter in BingoLetter.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1.5),
              child: Container(
                height: compact ? 22 : 26,
                decoration: BoxDecoration(
                  color: ballColor(
                    letter,
                  ).withValues(alpha: isDark ? 0.24 : 0.16),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: ballColor(
                      letter,
                    ).withValues(alpha: isDark ? 0.55 : 0.28),
                  ),
                ),
                alignment: Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    letter.label,
                    style: TextStyle(
                      color: isDark
                          ? Color.lerp(ballColor(letter), Colors.white, 0.55)
                          : Color.alphaBlend(
                              Colors.black.withValues(alpha: 0.18),
                              ballColor(letter),
                            ),
                      fontFamily: AppTheme.displayFont,
                      fontWeight: FontWeight.w700,
                      fontSize: compact ? 14 : 16,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _cell(BuildContext context, int index, int column, Color cellBase) {
    final bool isFree = index == BingoCard.freeCellIndex;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String label =
        cellLabel?.call(card, index) ?? _defaultLabel(card, index, l10n);
    final BingoLetter letter = BingoLetter.values[column];

    return _BingoCell(
      index: index,
      isFree: isFree,
      isMarked: marked.contains(index),
      isWinner: winningCells.contains(index),
      label: label,
      numberFontSize: numberFontSize,
      compact: compact,
      markingColor: markingColor,
      cellBase: cellBase,
      canTap: !isFree && onCellTap != null,
      onTap: onCellTap,
      semanticsLabel: isFree
          ? l10n.cellSemanticsFree(card.cartelaNo)
          : l10n.cellSemantics(
              card.cartelaNo,
              letter.label,
              label,
              marked.contains(index) ? l10n.marked : l10n.unmarked,
            ),
    );
  }
}

/// One tappable cell with a springy "stamped" daub when it gets marked.
class _BingoCell extends StatefulWidget {
  const _BingoCell({
    required this.index,
    required this.isFree,
    required this.isMarked,
    required this.isWinner,
    required this.label,
    required this.numberFontSize,
    required this.compact,
    required this.markingColor,
    required this.cellBase,
    required this.canTap,
    required this.onTap,
    required this.semanticsLabel,
  });

  final int index;
  final bool isFree;
  final bool isMarked;
  final bool isWinner;
  final String label;
  final double numberFontSize;
  final bool compact;
  final Color markingColor;
  final Color cellBase;
  final bool canTap;
  final void Function(int index)? onTap;
  final String semanticsLabel;

  @override
  State<_BingoCell> createState() => _BingoCellState();
}

class _BingoCellState extends State<_BingoCell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _stamp;

  @override
  void initState() {
    super.initState();
    _stamp = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      value: widget.isMarked && !widget.isFree ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant _BingoCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool justMarked =
        widget.isMarked && !oldWidget.isMarked && !widget.isFree;
    if (justMarked) {
      _stamp.forward(from: 0);
    } else if (!widget.isMarked) {
      _stamp.value = 0;
    }
  }

  @override
  void dispose() {
    _stamp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final bool marked = widget.isMarked;
    final bool free = widget.isFree;
    final bool winner = widget.isWinner;
    final Brightness brightness = Theme.of(context).brightness;
    final bool isDark = brightness == Brightness.dark;
    final Color paperFree = AppTheme.paperFree(brightness);
    final Color paperInk = AppTheme.paperInk(brightness);
    final Color paperLine = AppTheme.paperLine(brightness);
    final Color fill = marked
        ? (free
              ? paperFree.withValues(alpha: isDark ? 0.20 : 0.16)
              : widget.markingColor)
        : widget.cellBase;
    final Color ink = free
        ? paperFree
        : marked
        ? AppTheme.contrastOnColor(widget.markingColor)
        : paperInk;
    final Color line = winner
        ? AppTheme.winGoldBorder
        : free
        ? paperFree.withValues(alpha: isDark ? 0.65 : 0.5)
        : marked
        ? Color.alphaBlend(
            Colors.black.withValues(alpha: 0.22),
            widget.markingColor,
          )
        : paperLine.withValues(alpha: 0.78);
    final double radius = widget.compact ? 6 : 8;

    final Animation<double> pop = Tween<double>(
      begin: 0.72,
      end: 1,
    ).animate(CurvedAnimation(parent: _stamp, curve: Curves.easeOutBack));

    final Widget numberLabel = Text(
      widget.label,
      textAlign: TextAlign.center,
      maxLines: 1,
      style: TextStyle(
        fontFamily: AppTheme.displayFont,
        fontSize: widget.numberFontSize,
        fontWeight: marked ? FontWeight.w700 : FontWeight.w600,
        color: ink,
        height: 1,
      ),
    );

    return Padding(
      padding: EdgeInsets.all(widget.compact ? 1.5 : 2.5),
      child: Semantics(
        button: widget.canTap,
        selected: marked,
        label: widget.semanticsLabel,
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: line, width: winner ? 2.4 : 1),
            boxShadow: winner
                ? <BoxShadow>[
                    BoxShadow(
                      color: AppTheme.winGoldBorder.withValues(alpha: 0.55),
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(radius),
            child: InkWell(
              onTap: widget.canTap
                  ? () {
                      HapticFeedback.selectionClick();
                      SystemSound.play(SystemSoundType.click);
                      widget.onTap!(widget.index);
                    }
                  : null,
              borderRadius: BorderRadius.circular(radius),
              splashColor: (marked ? Colors.white : paperFree).withValues(
                alpha: 0.18,
              ),
              highlightColor: (marked ? Colors.white : paperFree).withValues(
                alpha: 0.08,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (winner)
                    Positioned(
                      top: 2,
                      right: 2,
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        size: widget.compact ? 8 : 10,
                        color: isDark
                            ? AppTheme.winGoldBorder
                            : const Color(0xFF7A5000),
                      ),
                    ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 1,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: free
                            ? Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.star_rounded,
                                    size: widget.compact ? 13 : 16,
                                    color: paperFree,
                                  ),
                                  Text(
                                    widget.label,
                                    style: TextStyle(
                                      fontSize: widget.compact ? 8 : 9.5,
                                      fontWeight: FontWeight.w900,
                                      color: paperFree,
                                      height: 1.0,
                                    ),
                                  ),
                                ],
                              )
                            : marked && !reduceMotion
                            ? ScaleTransition(scale: pop, child: numberLabel)
                            : numberLabel,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rebuilds its child with a slowly breathing gold glow while [enabled].
class _GlowFrame extends StatefulWidget {
  const _GlowFrame({required this.enabled, required this.builder});

  final bool enabled;
  final Widget Function(double t) builder;

  @override
  State<_GlowFrame> createState() => _GlowFrameState();
}

class _GlowFrameState extends State<_GlowFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _reduceMotion = false;

  /// `pumpAndSettle` never completes against an endless animation, so the
  /// breathing glow is frozen to its steady state under widget tests.
  bool get _isTestEnvironment => WidgetsBinding.instance.runtimeType
      .toString()
      .contains('TestWidgetsFlutterBinding');

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _sync();
  }

  @override
  void didUpdateWidget(covariant _GlowFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final bool run = widget.enabled && !_reduceMotion && !_isTestEnvironment;
    if (run) {
      if (!_controller.isAnimating) {
        _controller.repeat(reverse: true);
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
      }
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || _reduceMotion || _isTestEnvironment) {
      return widget.builder(0);
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) =>
          widget.builder(Curves.easeInOut.transform(_controller.value)),
    );
  }
}
