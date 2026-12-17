/// Central state controller for Hareg Bingo.
library;

import 'package:flutter/material.dart';

import '../logic/game_engine.dart';
import '../models/bingo_ball.dart';
import '../models/bingo_card.dart';
import '../services/card_storage.dart';

/// Sorting conditions selectable in the Sorting Mode sheet; several may be
/// combined (applied in selection order).
enum SortCondition { cartelaNo, closestToGame, leastMarked }

extension SortConditionX on SortCondition {
  String get shortCode => switch (this) {
    SortCondition.cartelaNo => 'CART',
    SortCondition.closestToGame => 'GAME',
    SortCondition.leastMarked => 'LMRK',
  };
}

/// Summary of a batch cartela addition.
class AddCardsResult {
  const AddCardsResult({
    required this.addedCount,
    required this.alreadyActiveCount,
    this.firstInvalidCartela,
  });

  final int addedCount;
  final int alreadyActiveCount;
  final int? firstInvalidCartela;
}

/// Newly announced win for a single card.
class CardWinAnnouncement {
  const CardWinAnnouncement({
    required this.card,
    required this.result,
    List<WinCheckResult>? results,
  }) : results = results ?? const <WinCheckResult>[];

  final BingoCard card;

  /// First completed pattern, kept for callers that expect a single result.
  final WinCheckResult result;

  /// Every completed pattern when multiple win patterns are active.
  final List<WinCheckResult> results;

  Iterable<WinCheckResult> get allResults =>
      results.isEmpty ? <WinCheckResult>[result] : results;
}

/// Result of toggling a number across all active cartelas.
class ToggleNumberResult {
  const ToggleNumberResult({
    required this.value,
    required this.isMarked,
    required this.affectedCards,
    required this.newWins,
  });

  final int value;
  final bool isMarked;
  final int affectedCards;
  final List<CardWinAnnouncement> newWins;
}

/// Holds active cards, cross-card marks, win states, and preferences.
class BingoController extends ChangeNotifier {
  BingoController({Future<List<BingoCard>> Function()? libraryLoader})
    : _libraryLoader = libraryLoader ?? CardLibraryLoader.loadPregenerated;

  static const int maxRecentBalls = 12;
  static const double minCardFontSize = 12.0;
  static const double maxCardFontSize = 36.0;

  /// Colour candidates offered by the Marking Color sheet.
  static const List<int> markingColorValues = <int>[
    0xFFE53935,
    0xFFD81B60,
    0xFFF9A825,
    0xFF43A047,
    0xFF00897B,
    0xFF1E88E5,
    0xFF3949AB,
    0xFF8E24AA,
  ];

  final Future<List<BingoCard>> Function() _libraryLoader;

  Map<int, BingoCard>? _libraryByCartela;
  bool _isLoadingLibrary = false;
  List<BingoCard> _cards = <BingoCard>[];

  /// Cartela number -> marked cell indexes (FREE centre included).
  final Map<int, Set<int>> _marks = <int, Set<int>>{};

  /// Cartela number -> completed pattern cells (gold highlight).
  final Map<int, List<int>> _winningCells = <int, List<int>>{};

  /// Cards whose current win was already announced.
  final Set<int> _announcedWinCartelas = <int>{};

  final Set<int> _selectedModeIndexes = <int>{};
  Set<SortCondition> _sortConditions = <SortCondition>{
    SortCondition.closestToGame,
  };
  double _cardNumberFontSize = CardStorage.defaultCardNumberFontSize;
  Color _markingColor = const Color(CardStorage.defaultMarkingColorValue);
  bool _qrUnlocked = false;
  String _languageCode = CardStorage.defaultLanguageCode;
  String _themeModeCode = CardStorage.defaultThemeModeCode;

  List<BingoCard> get cards => List<BingoCard>.unmodifiable(_cards);
  bool get isLoadingLibrary => _isLoadingLibrary;
  Set<int> get selectedModeIndexes =>
      Set<int>.unmodifiable(_selectedModeIndexes);
  List<GameMode> get selectedModes => <GameMode>[
    for (final int index in _selectedModeIndexes)
      if (index >= 0 && index < GameMode.values.length) GameMode.values[index],
  ];
  bool get hasSelectedModes => _selectedModeIndexes.isNotEmpty;

  /// Single-pattern compatibility getter; `-1` when zero or several are set.
  int get selectedModeIndex => _selectedModeIndexes.length == 1
      ? _selectedModeIndexes.first
      : CardStorage.noGameModeIndex;
  GameMode? get selectedMode =>
      selectedModes.isEmpty ? null : selectedModes.first;
  Set<SortCondition> get sortConditions =>
      Set<SortCondition>.unmodifiable(_sortConditions);
  double get cardNumberFontSize => _cardNumberFontSize;
  Color get markingColor => _markingColor;
  bool get qrUnlocked => _qrUnlocked;
  String get languageCode => _languageCode;
  String get themeModeCode => _themeModeCode;

  int get winningCardsCount => _winningCells.length;

  bool get hasRoundProgress =>
      _cards.any((BingoCard card) => markedCount(card) > 0);

  Set<int> marksFor(int cartelaNo) =>
      Set<int>.unmodifiable(_marks[cartelaNo] ?? const <int>{});

  List<int> winningCellsFor(int cartelaNo) =>
      _winningCells[cartelaNo] ?? const <int>[];

  /// Cartela numbers that currently complete at least one selected pattern.
  List<int> get winningCartelaNumbers =>
      _winningCells.keys.toList(growable: false)..sort();

  // ------------------------------ Load / Save -----------------------------

  /// Restores persisted cards, marks, caller history, and user preferences.
  /// Returns the first persisted cartela that failed validation, if any.
  Future<int?> loadState() async {
    final ({List<BingoCard> cards, int? firstBrokenCartela}) parsed =
        _parseSavedCards(CardStorage.loadActiveCardsRaw());
    final Map<int, Set<int>> savedMarks = CardStorage.loadCardMarks();

    final Set<int> modeIndexes = <int>{
      for (final int index in CardStorage.loadSelectedGameModes())
        if (index >= 0 && index < GameMode.values.length) index,
    };

    final double fontSize = CardStorage.loadCardNumberFontSize()
        .clamp(minCardFontSize, maxCardFontSize)
        .toDouble();
    final Color markingColor = Color(CardStorage.loadMarkingColor());
    final bool qrUnlocked = CardStorage.loadQrUnlocked();
    final List<String> sortNames = CardStorage.loadSortConditions();
    final String savedLanguage = CardStorage.loadLanguageCode();
    final String languageCode =
        CardStorage.supportedLanguageCodes.contains(savedLanguage)
        ? savedLanguage
        : CardStorage.defaultLanguageCode;
    final String themeModeCode = CardStorage.loadThemeModeCode();

    final Set<SortCondition> restoredSort = <SortCondition>{
      for (final String name in sortNames)
        if (_sortConditionByName(name) != null) _sortConditionByName(name)!,
    };

    _cards = parsed.cards;
    _marks
      ..clear()
      ..addAll(savedMarks);
    for (final BingoCard card in _cards) {
      final Set<int> cardMarks = _marks.putIfAbsent(
        card.cartelaNo,
        () => <int>{},
      );
      cardMarks.add(BingoCard.freeCellIndex);
    }

    _selectedModeIndexes
      ..clear()
      ..addAll(modeIndexes);
    _cardNumberFontSize = fontSize;
    _markingColor = markingColor;
    _qrUnlocked = qrUnlocked;
    _sortConditions = restoredSort.isEmpty
        ? <SortCondition>{SortCondition.closestToGame}
        : restoredSort;
    _languageCode = languageCode;
    _themeModeCode = themeModeCode;

    _winningCells.clear();
    _announcedWinCartelas.clear();
    _recomputeAllWins(silent: true);
    _applyCombinedSort();
    notifyListeners();

    if (parsed.firstBrokenCartela != null) {
      return parsed.firstBrokenCartela;
    }
    return null;
  }

  ({List<BingoCard> cards, int? firstBrokenCartela}) _parseSavedCards(
    List<Map<String, dynamic>> raw,
  ) {
    final List<BingoCard> rebuilt = <BingoCard>[];
    int? firstBrokenCartela;
    for (final Map<String, dynamic> entry in raw) {
      final Object? cartelaRaw = entry['cartela_no'];
      final Object? numbersRaw = entry['bingo_numbers'];
      if (cartelaRaw is! num || numbersRaw is! List<dynamic>) {
        firstBrokenCartela ??= 0;
        continue;
      }
      final int cartelaNo = cartelaRaw.toInt();
      if (numbersRaw.length != BingoCard.cellCount - 1) {
        firstBrokenCartela ??= cartelaNo;
        continue;
      }
      final List<int> flat = <int>[];
      bool validValues = true;
      for (final dynamic value in numbersRaw) {
        if (value is! num) {
          validValues = false;
          break;
        }
        final int n = value.toInt();
        if (n < 1 || n > 75) {
          validValues = false;
          break;
        }
        flat.add(n);
      }
      if (!validValues) {
        firstBrokenCartela ??= cartelaNo;
        continue;
      }
      rebuilt.add(
        BingoCard(
          id: ((entry['id'] as num?)?.toInt()) ?? cartelaNo,
          cartelaNo: cartelaNo,
          numbers: <int>[
            ...flat.take(BingoCard.freeCellIndex),
            BingoCard.freeCellValue,
            ...flat.skip(BingoCard.freeCellIndex),
          ],
        ),
      );
    }
    return (cards: rebuilt, firstBrokenCartela: firstBrokenCartela);
  }

  Future<void> _saveSessionState() async {
    await CardStorage.saveActiveCards(_cards);
    await CardStorage.saveCardMarks(_marks);
  }

  // ------------------------------- Cards ----------------------------------

  Future<Map<int, BingoCard>> _ensureLibraryIndex() async {
    if (_libraryByCartela != null) {
      return _libraryByCartela!;
    }
    _isLoadingLibrary = true;
    notifyListeners();
    try {
      final List<BingoCard> loaded = await _libraryLoader();
      final Map<int, BingoCard> index = <int, BingoCard>{
        for (final BingoCard card in loaded) card.cartelaNo: card,
      };
      _libraryByCartela = index;
      return index;
    } finally {
      _isLoadingLibrary = false;
      notifyListeners();
    }
  }

  /// Adds one or more pre-generated cartelas in a single batched update.
  Future<AddCardsResult> addCartelas(List<int> cartelaNumbers) async {
    final Map<int, BingoCard> library = await _ensureLibraryIndex();
    final Set<int> existing = <int>{
      for (final BingoCard card in _cards) card.cartelaNo,
    };

    int addedCount = 0;
    int alreadyActiveCount = 0;
    int? firstInvalid;

    for (final int cartelaNo in cartelaNumbers) {
      if (existing.contains(cartelaNo)) {
        alreadyActiveCount++;
        continue;
      }
      final BingoCard? candidate = library[cartelaNo];
      if (candidate == null) {
        firstInvalid ??= cartelaNo;
        continue;
      }
      _cards.add(candidate);
      existing.add(cartelaNo);
      _marks[cartelaNo] = <int>{BingoCard.freeCellIndex};
      _recheckWin(candidate, silent: true);
      addedCount++;
    }

    if (addedCount > 0) {
      _applyCombinedSort();
      notifyListeners();
      await _saveSessionState();
    }

    return AddCardsResult(
      addedCount: addedCount,
      alreadyActiveCount: alreadyActiveCount,
      firstInvalidCartela: firstInvalid,
    );
  }

  Future<void> deleteCard(BingoCard card) async {
    _cards.removeWhere((BingoCard c) => c.cartelaNo == card.cartelaNo);
    _marks.remove(card.cartelaNo);
    _winningCells.remove(card.cartelaNo);
    _announcedWinCartelas.remove(card.cartelaNo);
    notifyListeners();
    await _saveSessionState();
  }

  Future<void> deleteAllCards() async {
    _cards.clear();
    _marks.clear();
    _winningCells.clear();
    _announcedWinCartelas.clear();
    notifyListeners();
    await _saveSessionState();
  }

  // ------------------------------ Marking ---------------------------------

  /// Player-perspective tap: toggling a cell toggles its number across all
  /// active cartelas containing that number.
  ToggleNumberResult? toggleCell(BingoCard card, int index) {
    if (index < 0 ||
        index >= BingoCard.cellCount ||
        index == BingoCard.freeCellIndex) {
      return null;
    }
    return toggleNumberAcrossAllCards(card.numbers[index]);
  }

  /// Toggles [value] across every active cartela. If marked on any card, it
  /// unmarks everywhere; otherwise it marks on every card containing [value].
  ToggleNumberResult toggleNumberAcrossAllCards(int value) {
    final bool unmarkAll = isNumberMarkedOnAnyCard(value);
    int affectedCards = 0;

    for (final BingoCard card in _cards) {
      final Set<int> marks = _marks.putIfAbsent(
        card.cartelaNo,
        () => <int>{BingoCard.freeCellIndex},
      );
      bool touchedCard = false;
      for (int index = 0; index < BingoCard.cellCount; index++) {
        if (index == BingoCard.freeCellIndex) {
          continue;
        }
        if (card.numbers[index] == value) {
          final bool changed = unmarkAll
              ? marks.remove(index)
              : marks.add(index);
          if (changed) {
            touchedCard = true;
          }
        }
      }
      if (touchedCard) {
        affectedCards++;
      }
    }

    final List<CardWinAnnouncement> newWins = _recomputeAllWins(silent: false);
    // Keep mark/game-based sorting (Closest to Game, Least Marked) accurate.
    _applyCombinedSort();
    notifyListeners();
    _saveSessionState();

    return ToggleNumberResult(
      value: value,
      isMarked: !unmarkAll,
      affectedCards: affectedCards,
      newWins: newWins,
    );
  }

  bool isNumberMarkedOnAnyCard(int value) {
    for (final BingoCard card in _cards) {
      final Set<int>? marks = _marks[card.cartelaNo];
      if (marks == null) {
        continue;
      }
      for (final int index in marks) {
        if (index != BingoCard.freeCellIndex && card.numbers[index] == value) {
          return true;
        }
      }
    }
    return false;
  }

  /// Distinct called numbers already marked on at least one cartela, grouped
  /// by their BINGO letter. Used by the dock badges.
  Map<BingoLetter, int> markedCountsByLetter() {
    final Set<int> values = <int>{};
    for (final BingoCard card in _cards) {
      final Set<int>? marks = _marks[card.cartelaNo];
      if (marks == null) {
        continue;
      }
      for (final int index in marks) {
        if (index != BingoCard.freeCellIndex) {
          values.add(card.numbers[index]);
        }
      }
    }
    final Map<BingoLetter, int> counts = <BingoLetter, int>{
      for (final BingoLetter letter in BingoLetter.values) letter: 0,
    };
    for (final int value in values) {
      final BingoLetter letter = letterForValue(value);
      counts[letter] = counts[letter]! + 1;
    }
    return counts;
  }

  int markedCount(BingoCard card) {
    final Set<int>? marks = _marks[card.cartelaNo];
    if (marks == null) {
      return 0;
    }
    return marks.contains(BingoCard.freeCellIndex)
        ? marks.length - 1
        : marks.length;
  }

  /// Fewest additional marks this cartela needs to complete any winning
  /// pattern among the selected game modes. Returns `-markedCount` when no
  /// game mode is selected, so the sort falls back to "most marked first".
  int distanceToGame(BingoCard card) {
    final List<GameMode> modes = selectedModes;
    if (modes.isEmpty) {
      return -markedCount(card);
    }
    final Set<int> marks = _marks[card.cartelaNo] ?? const <int>{};
    final List<bool> grid = List<bool>.generate(
      BingoCard.cellCount,
      (int index) => index == BingoCard.freeCellIndex || marks.contains(index),
    );
    int best = BingoCard.cellCount;
    for (final GameMode mode in modes) {
      final int distance = GameEngine.remainingToWin(mode, marked: grid);
      if (distance < best) {
        best = distance;
      }
      if (best == 0) {
        break;
      }
    }
    return best;
  }

  // ----------------------------- Win checks -------------------------------

  CardWinAnnouncement? _recheckWin(BingoCard card, {required bool silent}) {
    final List<GameMode> modes = selectedModes;
    if (modes.isEmpty) {
      _winningCells.remove(card.cartelaNo);
      _announcedWinCartelas.remove(card.cartelaNo);
      return null;
    }

    final Set<int> marks = _marks[card.cartelaNo] ?? const <int>{};
    final List<bool> markedGrid = List<bool>.generate(
      BingoCard.cellCount,
      (int index) => marks.contains(index),
    );

    final List<WinCheckResult> completed = <WinCheckResult>[];
    final Set<int> winningCells = <int>{};
    for (final GameMode mode in modes) {
      final WinCheckResult result = GameEngine.check(mode, marked: markedGrid);
      if (result.hasWin) {
        completed.add(result);
        winningCells.addAll(result.winningCells);
      }
    }

    if (completed.isNotEmpty) {
      _winningCells[card.cartelaNo] = winningCells.toList()..sort();
      final bool newlyAnnounced = _announcedWinCartelas.add(card.cartelaNo);
      if (newlyAnnounced && !silent) {
        return CardWinAnnouncement(
          card: card,
          result: completed.first,
          results: completed,
        );
      }
      return null;
    }

    _winningCells.remove(card.cartelaNo);
    _announcedWinCartelas.remove(card.cartelaNo);
    return null;
  }

  List<CardWinAnnouncement> _recomputeAllWins({required bool silent}) {
    final List<CardWinAnnouncement> announcements = <CardWinAnnouncement>[];
    for (final BingoCard card in _cards) {
      final CardWinAnnouncement? win = _recheckWin(card, silent: silent);
      if (win != null) {
        announcements.add(win);
      }
    }
    return announcements;
  }

  Future<void> resetRound() async {
    for (final Set<int> marks in _marks.values) {
      marks
        ..clear()
        ..add(BingoCard.freeCellIndex);
    }
    _winningCells.clear();
    _announcedWinCartelas.clear();
    _recomputeAllWins(silent: true);
    // All cards return to equal marks; re-apply so any active mark sort resets.
    _applyCombinedSort();
    notifyListeners();
    await _saveSessionState();
  }

  // --------------------------- Settings & Sort ----------------------------

  Future<void> setGameMode(int index) async {
    await setGameModes(
      index >= 0 && index < GameMode.values.length ? <int>{index} : <int>{},
    );
  }

  /// Replaces the active win patterns. Empty means win detection is off.
  Future<void> setGameModes(Set<int> indexes) async {
    final Set<int> normalized = <int>{
      for (final int index in indexes)
        if (index >= 0 && index < GameMode.values.length) index,
    };
    _selectedModeIndexes
      ..clear()
      ..addAll(normalized);
    _winningCells.clear();
    _announcedWinCartelas.clear();
    _recomputeAllWins(silent: true);
    // Closest to Game depends on the selected modes, so re-rank immediately.
    _applyCombinedSort();
    notifyListeners();

    if (normalized.isEmpty) {
      await CardStorage.clearSelectedGameModes();
    } else {
      await CardStorage.saveSelectedGameModes(normalized);
    }
  }

  Future<void> applySortConditions(Set<SortCondition> conditions) async {
    // Sorting can never be empty: closest-to-game is the resting default.
    _sortConditions = conditions.isEmpty
        ? <SortCondition>{SortCondition.closestToGame}
        : <SortCondition>{...conditions};
    _applyCombinedSort();
    notifyListeners();
    await CardStorage.saveSortConditions(<String>[
      for (final SortCondition c in _sortConditions) c.name,
    ]);
  }

  void _applyCombinedSort() {
    final List<SortCondition> conditions = _sortConditions.toList();
    _cards.sort((BingoCard a, BingoCard b) {
      for (final SortCondition condition in conditions) {
        final int comparison = switch (condition) {
          SortCondition.cartelaNo => a.cartelaNo.compareTo(b.cartelaNo),
          SortCondition.closestToGame => distanceToGame(
            a,
          ).compareTo(distanceToGame(b)),
          SortCondition.leastMarked => markedCount(a).compareTo(markedCount(b)),
        };
        if (comparison != 0) {
          return comparison;
        }
      }
      return a.cartelaNo.compareTo(b.cartelaNo);
    });
  }

  SortCondition? _sortConditionByName(String name) {
    // Migrate the old "Most Marked" condition to its game-aware replacement.
    if (name == 'mostMarked') {
      return SortCondition.closestToGame;
    }
    for (final SortCondition condition in SortCondition.values) {
      if (condition.name == name) {
        return condition;
      }
    }
    return null;
  }

  Future<void> setCardNumberFontSize(double size) async {
    final double clamped = size
        .clamp(minCardFontSize, maxCardFontSize)
        .toDouble();
    _cardNumberFontSize = clamped;
    notifyListeners();
    await CardStorage.saveCardNumberFontSize(clamped);
  }

  Future<void> setMarkingColor(Color color) async {
    _markingColor = color;
    notifyListeners();
    await CardStorage.saveMarkingColor(color.toARGB32());
  }

  Future<void> setQrUnlocked(bool unlocked) async {
    _qrUnlocked = unlocked;
    notifyListeners();
    await CardStorage.saveQrUnlocked(unlocked);
  }

  Future<void> setLanguageCode(String code) async {
    final String normalized = CardStorage.supportedLanguageCodes.contains(code)
        ? code
        : CardStorage.defaultLanguageCode;
    if (normalized == _languageCode) {
      return;
    }
    _languageCode = normalized;
    notifyListeners();
    await CardStorage.saveLanguageCode(normalized);
  }

  Future<void> setThemeModeCode(String code) async {
    final String normalized = CardStorage.supportedThemeModeCodes.contains(code)
        ? code
        : CardStorage.defaultThemeModeCode;
    if (normalized == _themeModeCode) {
      return;
    }
    _themeModeCode = normalized;
    notifyListeners();
    await CardStorage.saveThemeModeCode(normalized);
  }
}
