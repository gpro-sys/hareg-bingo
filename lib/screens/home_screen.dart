/// Hareg Bingo player-first home screen with responsive multi-card grid.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/bingo_controller.dart';
import '../dialogs/add_card_dialog.dart';
import '../dialogs/confirm_dialogs.dart';
import '../dialogs/game_mode_selector.dart';
import '../l10n/l10n.dart';
import '../logic/game_engine.dart';
import '../models/bingo_card.dart';
import '../services/card_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/bingo_card_widget.dart';
import '../widgets/bingo_celebration.dart';
import '../widgets/letter_mark_bar.dart';
import '../widgets/number_pad_sheet.dart';

enum _MenuAction {
  addCards,
  resetGame,
  markingColor,
  language,
  theme,
  deleteAll,
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.controller});

  /// Optional externally supplied controller (used for widget testing).
  final BingoController? controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final BingoController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? BingoController();
    // Restore the session after the first frame: loadState() notifies listeners
    // synchronously, and the root app listens for language changes.
    WidgetsBinding.instance.addPostFrameCallback((_) => _initSession());
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Future<void> _initSession() async {
    final int? brokenCartela = await _controller.loadState();
    if (brokenCartela != null && mounted) {
      _showSnack(AppLocalizations.of(context).errorParsingCard(brokenCartela));
    }
  }

  // ---------------------------- Card actions ------------------------------

  Future<void> _showAddCardModal() async {
    final List<int>? cartelas = await AddCardDialog.show(context);
    if (cartelas == null || !mounted) {
      return;
    }

    final AddCardsResult result = await _controller.addCartelas(cartelas);
    if (!mounted) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);

    if (result.firstInvalidCartela != null && result.addedCount == 0) {
      _showSnack(l10n.errorParsingCard(result.firstInvalidCartela!));
      return;
    }

    final List<String> parts = <String>[
      if (result.addedCount > 0) l10n.addedCount(result.addedCount),
      if (result.alreadyActiveCount > 0)
        l10n.alreadyActive(result.alreadyActiveCount),
      if (result.firstInvalidCartela != null)
        l10n.missingCartela(result.firstInvalidCartela!),
    ];
    if (parts.isNotEmpty) {
      _showSnack(parts.join(' · '));
    }
  }

  Future<void> _confirmDeleteCard(BingoCard card) async {
    if (await showConfirmDeleteCard(context, card) && mounted) {
      await _controller.deleteCard(card);
      if (mounted) {
        _showSnack(AppLocalizations.of(context).removedCartela(card.cartelaNo));
      }
    }
  }

  Future<void> _confirmDeleteAll() async {
    if (_controller.cards.isEmpty) {
      _showSnack(AppLocalizations.of(context).noCardsToDelete);
      return;
    }
    if (await showConfirmDeleteAll(context) && mounted) {
      await _controller.deleteAllCards();
      if (mounted) {
        _showSnack(AppLocalizations.of(context).allCardsDeleted);
      }
    }
  }

  Future<void> _confirmResetGame() async {
    if (await showConfirmResetGame(context) && mounted) {
      await _controller.resetRound();
      if (mounted) {
        _showSnack(AppLocalizations.of(context).resetGameDone);
      }
    }
  }

  // ---------------------------- Marking & Wins ----------------------------

  void _onCellTap(BingoCard card, int cellIndex) {
    final ToggleNumberResult? result = _controller.toggleCell(card, cellIndex);
    if (result != null) {
      _announceWins(result.newWins);
    }
  }

  void _announceWins(List<CardWinAnnouncement> wins) {
    if (wins.isEmpty || !mounted) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String headline = '${l10n.bingo}!';
    final String detail;
    if (wins.length == 1) {
      final CardWinAnnouncement win = wins.first;
      final String patterns = win.allResults
          .map((WinCheckResult r) => r.mode.localizedLabel(l10n))
          .toSet()
          .join(', ');
      detail = '${l10n.cartelaHeader('${win.card.cartelaNo}')}\n$patterns';
    } else {
      final String numbers = wins
          .map((CardWinAnnouncement w) => '#${w.card.cartelaNo}')
          .join(', ');
      detail = l10n.bingoMulti(wins.length, numbers);
    }
    unawaited(
      showBingoCelebration(
        context,
        headline: headline,
        detail: detail,
        hint: l10n.celebrationTapHint,
      ),
    );
  }

  // ---------------------------- Quick Mark --------------------------------

  Future<void> _showLetterMarkSheet(BingoLetter letter) async {
    if (_controller.cards.isEmpty) {
      _showSnack(AppLocalizations.of(context).addCardsFirst);
      return;
    }
    await showLetterNumbersSheet(
      context,
      controller: _controller,
      letter: letter,
      onNumberToggled: (ToggleNumberResult result) =>
          _announceWins(result.newWins),
    );
  }

  // ---------------------------- Sheets & Pickers --------------------------

  Future<void> _showGameTypeSheet() async {
    final Set<int>? result = await showGameModeSelector(
      context,
      currentIndexes: _controller.selectedModeIndexes,
    );
    if (result == null || !mounted) {
      return;
    }
    await _controller.setGameModes(result);
    if (mounted && result.isEmpty) {
      _showSnack(AppLocalizations.of(context).noGamePattern);
    }
  }

  Future<void> _showSortingModeDialog() async {
    final Set<SortCondition> working = <SortCondition>{
      ..._controller.sortConditions,
    };
    final Set<SortCondition>? selected =
        await showModalBottomSheet<Set<SortCondition>>(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          builder: (BuildContext context) {
            return StatefulBuilder(
              builder:
                  (
                    BuildContext context,
                    void Function(VoidCallback) setSheetState,
                  ) {
                    final AppLocalizations l10n = AppLocalizations.of(context);
                    return SafeArea(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.sortingModeTitle,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.sortingModeHint,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                for (final SortCondition condition
                                    in SortCondition.values)
                                  FilterChip(
                                    label: Text(
                                      '${condition.shortCode} · '
                                      '${condition.localizedLabel(l10n)}',
                                    ),
                                    selected: working.contains(condition),
                                    onSelected: (bool isSelected) =>
                                        setSheetState(
                                          () => isSelected
                                              ? working.add(condition)
                                              : working.remove(condition),
                                        ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    child: Text(l10n.cancel),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: FilledButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(working),
                                    child: Text(l10n.apply),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
            );
          },
        );

    if (selected == null || !mounted) {
      return;
    }
    await _controller.applySortConditions(selected);
    if (mounted && selected.isNotEmpty) {
      _showSnack(
        AppLocalizations.of(
          context,
        ).sortedBy(selected.map((SortCondition c) => c.shortCode).join(' + ')),
      );
    }
  }

  void _showMarkingColorDialog() {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  AppLocalizations.of(context).markingColorTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    for (final int value in BingoController.markingColorValues)
                      _markingColorSwatch(sheetContext, value),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _markingColorSwatch(BuildContext sheetContext, int value) {
    final Color color = Color(value);
    final bool selected = _controller.markingColor.toARGB32() == value;
    final Color checkColor = AppTheme.contrastOnColor(color);
    return InkWell(
      onTap: () {
        _controller.setMarkingColor(color);
        Navigator.of(sheetContext).pop();
      },
      customBorder: const CircleBorder(),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: selected
              ? Border.all(
                  color: Theme.of(context).colorScheme.onSurface,
                  width: 3,
                )
              : null,
        ),
        alignment: Alignment.center,
        child: selected ? Icon(Icons.check_rounded, color: checkColor) : null,
      ),
    );
  }

  Future<void> _showLanguageDialog() async {
    final String? selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) {
        final AppLocalizations l10n = AppLocalizations.of(context);
        final ColorScheme scheme = Theme.of(context).colorScheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    l10n.languageTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                for (final String code in appLanguageCodes)
                  ListTile(
                    leading: Icon(
                      Icons.translate_rounded,
                      color: _controller.languageCode == code
                          ? scheme.primary
                          : scheme.outline,
                    ),
                    title: Text(languageName(l10n, code)),
                    trailing: _controller.languageCode == code
                        ? Icon(Icons.check_rounded, color: scheme.primary)
                        : null,
                    selected: _controller.languageCode == code,
                    onTap: () => Navigator.of(context).pop(code),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (selected != null) {
      await _controller.setLanguageCode(selected);
    }
  }

  Future<void> _showThemeDialog() async {
    final String? selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) {
        final AppLocalizations l10n = AppLocalizations.of(context);
        final ColorScheme scheme = Theme.of(context).colorScheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    l10n.themeTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                for (final String code in CardStorage.supportedThemeModeCodes)
                  ListTile(
                    leading: Icon(
                      _themeIcon(code),
                      color: _controller.themeModeCode == code
                          ? scheme.primary
                          : scheme.outline,
                    ),
                    title: Text(_themeLabel(l10n, code)),
                    trailing: _controller.themeModeCode == code
                        ? Icon(Icons.check_rounded, color: scheme.primary)
                        : null,
                    selected: _controller.themeModeCode == code,
                    onTap: () => Navigator.of(context).pop(code),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (selected != null) {
      await _controller.setThemeModeCode(selected);
    }
  }

  Future<void> _showMoreSheet() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final _MenuAction? action = await showModalBottomSheet<_MenuAction>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext context) {
        final ColorScheme scheme = Theme.of(context).colorScheme;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                  child: Text(
                    l10n.moreTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                _moreSectionHeader(context, l10n.sectionGame),
                ListTile(
                  leading: const Icon(Icons.add_card_outlined),
                  title: Text(l10n.menuAddCards),
                  onTap: () => Navigator.of(context).pop(_MenuAction.addCards),
                ),
                ListTile(
                  leading: const Icon(Icons.restart_alt_rounded),
                  title: Text(l10n.menuResetGame),
                  onTap: () => Navigator.of(context).pop(_MenuAction.resetGame),
                ),
                _moreSectionHeader(context, l10n.sectionAppearance),
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: Text(l10n.menuMarkingColor),
                  trailing: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: _controller.markingColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                  ),
                  onTap: () =>
                      Navigator.of(context).pop(_MenuAction.markingColor),
                ),
                ListTile(
                  leading: const Icon(Icons.translate_rounded),
                  title: Text(l10n.menuLanguage),
                  trailing: Text(
                    languageName(l10n, _controller.languageCode),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  onTap: () => Navigator.of(context).pop(_MenuAction.language),
                ),
                ListTile(
                  leading: const Icon(Icons.dark_mode_outlined),
                  title: Text(l10n.menuTheme),
                  trailing: Text(
                    _themeLabel(l10n, _controller.themeModeCode),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  onTap: () => Navigator.of(context).pop(_MenuAction.theme),
                ),
                _moreSectionHeader(context, l10n.sectionDanger, danger: true),
                ListTile(
                  leading: Icon(
                    Icons.delete_sweep_outlined,
                    color: scheme.error,
                  ),
                  title: Text(
                    l10n.menuDeleteAll,
                    style: TextStyle(
                      color: scheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: () => Navigator.of(context).pop(_MenuAction.deleteAll),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Text(
                    l10n.longPressRemoveHint,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (action == null || !mounted) {
      return;
    }
    switch (action) {
      case _MenuAction.addCards:
        _showAddCardModal();
      case _MenuAction.resetGame:
        _confirmResetGame();
      case _MenuAction.markingColor:
        _showMarkingColorDialog();
      case _MenuAction.language:
        _showLanguageDialog();
      case _MenuAction.theme:
        _showThemeDialog();
      case _MenuAction.deleteAll:
        _confirmDeleteAll();
    }
  }

  Widget _moreSectionHeader(
    BuildContext context,
    String title, {
    bool danger = false,
  }) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: danger ? scheme.error : scheme.onSurfaceVariant,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  IconData _themeIcon(String code) => switch (code) {
    'light' => Icons.light_mode_rounded,
    'dark' => Icons.dark_mode_rounded,
    _ => Icons.brightness_auto_rounded,
  };

  String _themeLabel(AppLocalizations l10n, String code) => switch (code) {
    'light' => l10n.themeLight,
    'dark' => l10n.themeDark,
    _ => l10n.themeSystem,
  };

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          duration: const Duration(milliseconds: 2200),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      );
  }

  // -------------------------------- Build ---------------------------------

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, _) {
        final AppLocalizations l10n = AppLocalizations.of(context);
        final ColorScheme scheme = Theme.of(context).colorScheme;
        final List<BingoCard> cards = _controller.cards;
        final bool wide = MediaQuery.sizeOf(context).width >= 620;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 14,
            title: Row(
              children: <Widget>[
                _buildLogo(scheme),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    l10n.appTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppTheme.displayFont,
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      letterSpacing: 0.4,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              if (wide)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: FilledButton.icon(
                    onPressed: _showAddCardModal,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l10n.addCardsShort),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      visualDensity: VisualDensity.compact,
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                )
              else
                IconButton(
                  tooltip: l10n.addCardsShort,
                  onPressed: _showAddCardModal,
                  icon: const Icon(Icons.add_card_outlined),
                ),
              IconButton(
                tooltip: l10n.tooltipMoreOptions,
                onPressed: _showMoreSheet,
                icon: const Icon(Icons.more_vert_rounded),
              ),
            ],
          ),
          body: Stack(
            children: <Widget>[
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppTheme.backdropGradient(
                      Theme.of(context).brightness,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -150,
                left: -90,
                right: -90,
                height: 400,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppTheme.glowGradient(
                        Theme.of(context).brightness,
                      ),
                    ),
                  ),
                ),
              ),
              _buildScrollBody(context, cards),
            ],
          ),
          bottomNavigationBar: BingoLetterBar(
            hasCards: cards.isNotEmpty,
            markedCounts: _controller.markedCountsByLetter(),
            onLetterTap: _showLetterMarkSheet,
          ),
        );
      },
    );
  }

  Widget _buildLogo(ColorScheme scheme) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[scheme.primary, scheme.secondary],
        ),
        borderRadius: BorderRadius.circular(9),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(Icons.grid_view_rounded, size: 18, color: scheme.onPrimary),
    );
  }

  Widget _buildSessionBar(BuildContext context, ColorScheme scheme) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final List<GameMode> modes = _controller.selectedModes;
    final bool hasMode = modes.isNotEmpty;
    final String modeText = !hasMode
        ? l10n.selectWinPattern
        : modes.length == 1
        ? modes.first.localizedLabel(l10n)
        : l10n.winPatternsCount(modes.length);
    final bool hasWins = _controller.winningCardsCount > 0;
    final int nearWinCount = _nearWinCount();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: isDark ? 0.28 : 0.62),
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : const Color(0xFFD9CCF5),
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: <Widget>[
            if (_controller.cards.isNotEmpty) ...<Widget>[
              _buildCountPill(context, scheme, l10n),
              const SizedBox(width: 8),
            ],
            ActionChip(
              avatar: Icon(
                hasMode ? Icons.emoji_events_outlined : Icons.tune_rounded,
                size: 16,
                color: hasMode ? scheme.primary : scheme.onSurfaceVariant,
              ),
              label: Text(
                modeText,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: hasMode
                      ? (isDark ? const Color(0xFF7EF0AE) : scheme.primary)
                      : scheme.onSurfaceVariant,
                ),
              ),
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: 0.10)
                  : Colors.white.withValues(alpha: 0.85),
              side: BorderSide(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.16)
                    : const Color(0xFFD9CCF5),
              ),
              visualDensity: VisualDensity.compact,
              onPressed: _showGameTypeSheet,
            ),
            const SizedBox(width: 8),
            _buildSortChip(context, scheme, l10n),
            if (hasWins) ...<Widget>[
              const SizedBox(width: 8),
              _buildWinBadge(context, l10n),
            ] else if (nearWinCount > 0) ...<Widget>[
              const SizedBox(width: 8),
              _buildNearWinBadge(context, l10n, nearWinCount),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCountPill(
    BuildContext context,
    ColorScheme scheme,
    AppLocalizations l10n,
  ) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.10)
            : Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.16)
              : const Color(0xFFD9CCF5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.grid_view_rounded,
            size: 14,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 5),
          Text(
            l10n.cartelaCount(_controller.cards.length),
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortChip(
    BuildContext context,
    ColorScheme scheme,
    AppLocalizations l10n,
  ) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Set<SortCondition> conditions = _controller.sortConditions;
    final bool active = conditions.isNotEmpty;
    final String label = !active
        ? l10n.sortChipNone
        : conditions.length == 1
        ? l10n.sortChipOne(conditions.first.localizedLabel(l10n))
        : l10n.sortChipMany(conditions.length);
    final Color background = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.white.withValues(alpha: 0.85);
    final BorderSide side = BorderSide(
      color: isDark
          ? Colors.white.withValues(alpha: 0.16)
          : const Color(0xFFD9CCF5),
    );
    final TextStyle textStyle = TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w700,
      color: active ? scheme.primary : scheme.onSurfaceVariant,
    );

    if (!active) {
      return ActionChip(
        avatar: Icon(
          Icons.sort_rounded,
          size: 16,
          color: scheme.onSurfaceVariant,
        ),
        label: Text(label, style: textStyle),
        backgroundColor: background,
        side: side,
        visualDensity: VisualDensity.compact,
        onPressed: _showSortingModeDialog,
      );
    }

    return InputChip(
      avatar: Icon(Icons.sort_rounded, size: 16, color: scheme.primary),
      label: Text(label, style: textStyle),
      backgroundColor: background,
      side: side,
      visualDensity: VisualDensity.compact,
      onPressed: _showSortingModeDialog,
      onDeleted: _clearSortConditions,
      deleteIcon: const Icon(Icons.close_rounded, size: 15),
      deleteButtonTooltipMessage: l10n.clearSort,
    );
  }

  Widget _buildWinBadge(BuildContext context, AppLocalizations l10n) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: _showWinningCelebration,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFFFFE07A), AppTheme.winGoldBorder],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF3B2A00), width: 1),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppTheme.winGoldBorder.withValues(alpha: 0.5),
                blurRadius: 10,
              ),
            ],
          ),
          child: Text(
            l10n.winningCount(_controller.winningCardsCount),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: Color(0xFF3A2800),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNearWinBadge(
    BuildContext context,
    AppLocalizations l10n,
    int count,
  ) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF2B1D00).withValues(alpha: 0.9)
            : const Color(0xFFFFF4D6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.winAccent.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.bolt_rounded,
            size: 14,
            color: isDark ? const Color(0xFFFFD76A) : const Color(0xFF8A5A00),
          ),
          const SizedBox(width: 3),
          Text(
            l10n.nearWinCount(count),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: isDark ? const Color(0xFFFFD76A) : const Color(0xFF6B4A00),
            ),
          ),
        ],
      ),
    );
  }

  int _nearWinCount() {
    if (_controller.selectedModes.isEmpty) {
      return 0;
    }
    int count = 0;
    for (final BingoCard card in _controller.cards) {
      if (_controller.winningCellsFor(card.cartelaNo).isNotEmpty) {
        continue;
      }
      final int distance = _controller.distanceToGame(card);
      if (distance > 0 && distance <= 3) {
        count++;
      }
    }
    return count;
  }

  Future<void> _clearSortConditions() async {
    await _controller.applySortConditions(<SortCondition>{});
  }

  void _showWinningCelebration() {
    final List<int> winners = _controller.winningCartelaNumbers;
    if (winners.isEmpty || !mounted) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String patterns = _controller.selectedModes
        .map((GameMode mode) => mode.localizedLabel(l10n))
        .toSet()
        .join(', ');
    final String detail = winners.length == 1
        ? '${l10n.cartelaHeader('${winners.first}')}'
              '${patterns.isEmpty ? '' : '\n$patterns'}'
        : l10n.bingoMulti(
            winners.length,
            winners.map((int n) => '#$n').join(', '),
          );
    unawaited(
      showBingoCelebration(
        context,
        headline: '${l10n.bingo}!',
        detail: detail,
        hint: l10n.celebrationTapHint,
      ),
    );
  }

  Widget _buildScrollBody(BuildContext context, List<BingoCard> cards) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final int crossAxisCount = _columnsForWidth(width);
        final bool compact = crossAxisCount >= 2 && width < 820;
        final double horizontalPadding = width >= 900 ? 20 : 10;
        final double spacing = width >= 900 ? 14 : 10;

        final double totalHorizontalSpace =
            horizontalPadding * 2 + spacing * (crossAxisCount - 1);
        final double cardWidth =
            (width - totalHorizontalSpace) / crossAxisCount;
        // Deterministic height matching BingoCardWidget internals:
        // square 5x5 grid + fixed header (30) + letter strip + gaps + border.
        final double mainAxisExtent = cardWidth + (compact ? 65 : 73);

        // Key forces the grid to rebuild when sort conditions or font size
        // change, while the session bar scrolls away naturally above it.
        final Object gridKey = Object.hash(
          _controller.sortConditions.length,
          _controller.sortConditions.map((c) => c.index).toList(),
          _controller.cardNumberFontSize,
        );
        final bool hasMode = _controller.selectedModes.isNotEmpty;

        return CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: _buildSessionBar(context, Theme.of(context).colorScheme),
            ),
            if (_controller.isLoadingLibrary)
              const SliverToBoxAdapter(
                child: LinearProgressIndicator(minHeight: 2),
              ),
            if (cards.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyState(context),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  12,
                  horizontalPadding,
                  20,
                ),
                sliver: SliverGrid(
                  key: ValueKey<Object>(gridKey),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: spacing,
                    mainAxisSpacing: spacing,
                    mainAxisExtent: mainAxisExtent,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (BuildContext context, int index) {
                      final BingoCard card = cards[index];
                      final AppLocalizations l10n = AppLocalizations.of(
                        context,
                      );
                      final bool hasWin = _controller
                          .winningCellsFor(card.cartelaNo)
                          .isNotEmpty;
                      final int distance = hasMode
                          ? _controller.distanceToGame(card)
                          : 0;
                      final bool nearWin =
                          hasMode && !hasWin && distance > 0 && distance <= 3;
                      final String statText = hasWin
                          ? l10n.bingo
                          : nearWin
                          ? l10n.toGo(distance)
                          : '${_controller.markedCount(card)}/24';
                      return GestureDetector(
                        onLongPress: () {
                          HapticFeedback.mediumImpact();
                          _confirmDeleteCard(card);
                        },
                        child: BingoCardWidget(
                          key: ValueKey<int>(card.cartelaNo),
                          card: card,
                          marked: _controller.marksFor(card.cartelaNo),
                          numberFontSize: _controller.cardNumberFontSize,
                          markingColor: _controller.markingColor,
                          winningCells: _controller.winningCellsFor(
                            card.cartelaNo,
                          ),
                          statText: statText,
                          nearWin: nearWin,
                          compact: compact,
                          onCellTap: (int cellIndex) =>
                              _onCellTap(card, cellIndex),
                        ),
                      );
                    },
                    childCount: cards.length,
                    // Lets the sliver move existing card elements when
                    // mark-based sorting reorders the list.
                    findChildIndexCallback: (Key key) {
                      if (key is! ValueKey<int>) {
                        return null;
                      }
                      final int index = cards.indexWhere(
                        (BingoCard card) => card.cartelaNo == key.value,
                      );
                      return index < 0 ? null : index;
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  int _columnsForWidth(double width) {
    if (width >= 1200) {
      return 5;
    }
    if (width >= 900) {
      return 4;
    }
    if (width >= 600) {
      return 3;
    }
    // Always display at least 2 cartelas side-by-side on mobile displays.
    return 2;
  }

  Widget _buildEmptyState(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: isDark ? 0.88 : 0.96),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : const Color(0xFFD9CCF5),
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.10),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[scheme.primary, scheme.secondary],
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: scheme.primary.withValues(alpha: 0.4),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.style_rounded,
                    size: 40,
                    color: scheme.onPrimary,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.emptyTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.emptyBody,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const ValueKey<String>('empty-add-cards'),
                    onPressed: _showAddCardModal,
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: Text(l10n.addCardsButton),
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.onPrimary,
                      minimumSize: const Size(0, 54),
                      textStyle: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
