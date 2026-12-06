/// Hareg Bingo player-first home screen with responsive multi-card grid.
library;

import 'package:flutter/material.dart';

import '../controllers/bingo_controller.dart';
import '../dialogs/add_card_dialog.dart';
import '../dialogs/confirm_dialogs.dart';
import '../dialogs/game_mode_selector.dart';
import '../dialogs/qr_dialog.dart';
import '../l10n/l10n.dart';
import '../logic/game_engine.dart';
import '../models/bingo_card.dart';
import '../services/card_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/bingo_card_widget.dart';
import '../widgets/caller_console.dart';
import '../widgets/number_pad_sheet.dart';

enum _MenuAction {
  addCards,
  quickMark,
  qrCode,
  fontSize,
  markingColor,
  language,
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

  Future<void> _confirmResetRound() async {
    if (!_controller.hasRoundProgress) {
      return;
    }
    if (await showConfirmNewRound(context) && mounted) {
      await _controller.resetRound();
      if (mounted) {
        _showSnack(AppLocalizations.of(context).newRoundReset);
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
    if (wins.length == 1) {
      final CardWinAnnouncement win = wins.first;
      _showSnack(
        l10n.bingoAnnounce(
          win.card.cartelaNo,
          win.result.mode.localizedLabel(l10n),
        ),
      );
    } else {
      final String numbers = wins
          .map((CardWinAnnouncement w) => '#${w.card.cartelaNo}')
          .join(', ');
      _showSnack(l10n.bingoMulti(wins.length, numbers));
    }
  }

  // ---------------------------- Quick Mark --------------------------------

  Future<void> _showQuickMarkSheet() async {
    if (_controller.cards.isEmpty) {
      _showSnack(AppLocalizations.of(context).addCardsFirst);
      return;
    }
    await showQuickNumberBoardSheet(
      context,
      controller: _controller,
      onNumberToggled: (ToggleNumberResult result) =>
          _announceWins(result.newWins),
    );
  }

  // ---------------------------- Sheets & Pickers --------------------------

  Future<void> _showGameTypeSheet() async {
    final int? result = await showGameModeSelector(
      context,
      currentIndex: _controller.selectedModeIndex,
    );
    if (result == null || !mounted) {
      return;
    }
    await _controller.setGameMode(result);
    if (mounted && result < 0) {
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
          builder: (BuildContext context) {
            return StatefulBuilder(
              builder:
                  (
                    BuildContext context,
                    void Function(VoidCallback) setSheetState,
                  ) {
                    final AppLocalizations l10n = AppLocalizations.of(context);
                    return SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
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

  void _showFontSizeDrawer() {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return ListenableBuilder(
          listenable: _controller,
          builder: (BuildContext context, _) {
            final AppLocalizations l10n = AppLocalizations.of(context);
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      l10n.cardNumberFontSizeTitle,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      leading: const Icon(Icons.text_decrease_rounded),
                      title: Text(l10n.decrease),
                      trailing: Text(
                        l10n.pxValue(
                          _controller.cardNumberFontSize.toStringAsFixed(0),
                        ),
                      ),
                      onTap: () => _controller.setCardNumberFontSize(
                        _controller.cardNumberFontSize - 2,
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.text_increase_rounded),
                      title: Text(l10n.increase),
                      trailing: Text(
                        l10n.pxValue(
                          _controller.cardNumberFontSize.toStringAsFixed(0),
                        ),
                      ),
                      onTap: () => _controller.setCardNumberFontSize(
                        _controller.cardNumberFontSize + 2,
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.restart_alt_rounded),
                      title: Text(l10n.resetToDefault),
                      trailing: Text(
                        l10n.pxValue(
                          CardStorage.defaultCardNumberFontSize.toStringAsFixed(
                            0,
                          ),
                        ),
                      ),
                      onTap: () => _controller.setCardNumberFontSize(
                        CardStorage.defaultCardNumberFontSize,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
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

  Future<void> _onQrPressed() async {
    if (_controller.qrUnlocked) {
      await _openQrSheet();
      return;
    }
    final bool unlocked = await showPasswordDialog(context);
    if (!unlocked || !mounted) {
      return;
    }
    await _controller.setQrUnlocked(true);
    if (mounted) {
      _showSnack(AppLocalizations.of(context).unlockedQr);
      await _openQrSheet();
    }
  }

  Future<void> _openQrSheet() async {
    if (!mounted) {
      return;
    }
    if (_controller.cards.isEmpty) {
      _showSnack(AppLocalizations.of(context).addCardsFirst);
      return;
    }
    await showQrDialog(context, _controller.cards);
  }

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
        final bool hasSort = _controller.sortConditions.isNotEmpty;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 14,
            title: Row(
              children: <Widget>[
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.grid_view_rounded,
                    size: 18,
                    color: scheme.onPrimary,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        l10n.appTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                      if (cards.isNotEmpty)
                        Text(
                          '${l10n.cartelaCount(cards.length)}'
                          '${_controller.winningCardsCount > 0 ? ' · ${l10n.bingoCount(_controller.winningCardsCount)}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: _controller.winningCardsCount > 0
                                    ? AppTheme.winAccent
                                    : scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              IconButton(
                tooltip: l10n.tooltipSortingMode,
                onPressed: _showSortingModeDialog,
                icon: Badge(
                  isLabelVisible: hasSort,
                  label: Text('${_controller.sortConditions.length}'),
                  child: const Icon(Icons.sort_rounded),
                ),
              ),
              PopupMenuButton<_MenuAction>(
                tooltip: l10n.tooltipMoreOptions,
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (_MenuAction action) {
                  switch (action) {
                    case _MenuAction.addCards:
                      _showAddCardModal();
                    case _MenuAction.quickMark:
                      _showQuickMarkSheet();
                    case _MenuAction.qrCode:
                      _onQrPressed();
                    case _MenuAction.fontSize:
                      _showFontSizeDrawer();
                    case _MenuAction.markingColor:
                      _showMarkingColorDialog();
                    case _MenuAction.language:
                      _showLanguageDialog();
                    case _MenuAction.deleteAll:
                      _confirmDeleteAll();
                  }
                },
                itemBuilder: (BuildContext context) =>
                    <PopupMenuEntry<_MenuAction>>[
                      PopupMenuItem<_MenuAction>(
                        value: _MenuAction.addCards,
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.add_card_outlined),
                          title: Text(l10n.menuAddCards),
                        ),
                      ),
                      PopupMenuItem<_MenuAction>(
                        value: _MenuAction.quickMark,
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.dialpad_rounded),
                          title: Text(l10n.menuQuickMark),
                        ),
                      ),
                      PopupMenuItem<_MenuAction>(
                        value: _MenuAction.qrCode,
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            _controller.qrUnlocked
                                ? Icons.qr_code_2_rounded
                                : Icons.lock_outline_rounded,
                          ),
                          title: Text(l10n.menuQr),
                        ),
                      ),
                      const PopupMenuDivider(),
                      PopupMenuItem<_MenuAction>(
                        value: _MenuAction.fontSize,
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.format_size_rounded),
                          title: Text(l10n.menuFontSize),
                        ),
                      ),
                      PopupMenuItem<_MenuAction>(
                        value: _MenuAction.markingColor,
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.palette_outlined),
                          title: Text(l10n.menuMarkingColor),
                        ),
                      ),
                      PopupMenuItem<_MenuAction>(
                        value: _MenuAction.language,
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.translate_rounded),
                          title: Text(l10n.menuLanguage),
                        ),
                      ),
                      PopupMenuItem<_MenuAction>(
                        value: _MenuAction.deleteAll,
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.delete_sweep_outlined),
                          title: Text(l10n.menuDeleteAll),
                        ),
                      ),
                    ],
              ),
            ],
          ),
          body: Column(
            children: <Widget>[
              _buildStatusStrip(context, scheme),
              if (_controller.isLoadingLibrary)
                const LinearProgressIndicator(minHeight: 2),
              Expanded(child: _buildBody(context, cards)),
            ],
          ),
          bottomNavigationBar: PlayerBottomBar(
            hasCards: cards.isNotEmpty,
            hasRoundProgress: _controller.hasRoundProgress,
            onAddCards: _showAddCardModal,
            onQuickMark: _showQuickMarkSheet,
            onResetRound: _confirmResetRound,
          ),
        );
      },
    );
  }

  Widget _buildStatusStrip(BuildContext context, ColorScheme scheme) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final GameMode? mode = _controller.selectedMode;
    final bool hasMode = mode != null;
    final bool hasWins = _controller.winningCardsCount > 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).appBarTheme.backgroundColor,
        border: Border(
          bottom: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
      ),
      child: Row(
        children: <Widget>[
          Flexible(
            child: ActionChip(
              avatar: Icon(
                hasMode ? Icons.emoji_events_outlined : Icons.tune_rounded,
                size: 16,
                color: hasMode ? scheme.primary : scheme.onSurfaceVariant,
              ),
              label: Text(
                hasMode ? mode.localizedLabel(l10n) : l10n.selectWinPattern,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: hasMode ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
              visualDensity: VisualDensity.compact,
              onPressed: _showGameTypeSheet,
            ),
          ),
          const SizedBox(width: 8),
          if (hasWins)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.winGoldBorder.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.winGoldBorder.withValues(alpha: 0.8),
                ),
              ),
              child: Text(
                l10n.winningCount(_controller.winningCardsCount),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.winAccent,
                ),
              ),
            )
          else if (_controller.cards.isNotEmpty)
            Flexible(
              child: Text(
                l10n.syncedTap,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, List<BingoCard> cards) {
    if (cards.isEmpty) {
      return _buildEmptyState(context);
    }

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

        // Key forces GridView rebuild when sort conditions or font size change.
        final Object gridKey = Object.hash(
          _controller.sortConditions.length,
          _controller.sortConditions.map((c) => c.index).toList(),
          _controller.cardNumberFontSize,
        );

        return GridView.builder(
          key: ValueKey<Object>(gridKey),
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            12,
            horizontalPadding,
            20,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            mainAxisExtent: mainAxisExtent,
          ),
          // Lets the sliver move existing card elements when mark-based sorting
          // reorders the list, instead of matching children by index only.
          findChildIndexCallback: (Key key) {
            if (key is! ValueKey<int>) {
              return null;
            }
            final int index = cards.indexWhere(
              (BingoCard card) => card.cartelaNo == key.value,
            );
            return index < 0 ? null : index;
          },
          itemCount: cards.length,
          itemBuilder: (BuildContext context, int index) {
            final BingoCard card = cards[index];
            final AppLocalizations l10n = AppLocalizations.of(context);
            final bool hasWin = _controller
                .winningCellsFor(card.cartelaNo)
                .isNotEmpty;
            return BingoCardWidget(
              key: ValueKey<int>(card.cartelaNo),
              card: card,
              marked: _controller.marksFor(card.cartelaNo),
              numberFontSize: _controller.cardNumberFontSize,
              markingColor: _controller.markingColor,
              winningCells: _controller.winningCellsFor(card.cartelaNo),
              statText: hasWin
                  ? l10n.bingo
                  : '${_controller.markedCount(card)}/24',
              compact: compact,
              onCellTap: (int cellIndex) => _onCellTap(card, cellIndex),
              onDelete: () => _confirmDeleteCard(card),
            );
          },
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
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.style_rounded,
                      size: 34,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.emptyTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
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
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _showAddCardModal,
                      icon: const Icon(Icons.add_rounded),
                      label: Text(l10n.addCardsButton),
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
