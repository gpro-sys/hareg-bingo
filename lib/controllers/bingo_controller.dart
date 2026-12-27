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
    this.addedCartelaNumbers = const <int>[],
    this.alreadyActiveCartelaNumbers = const <int>[],
  });

  final int addedCount;
  final int alreadyActiveCount;
  final int? firstInvalidCartela;

  /// Cartela numbers that were actually added by this operation.
  final List<int> addedCartelaNumbers;

  /// Cartela numbers that were already active before this operation.
  final List<int> alreadyActiveCartelaNumbers;
}

/// Newly announced win for a single card.
class CardWinAnnouncement {
  const CardWinAnnouncement({required this.card, required this.result});

  final BingoCard card;
  final WinCheckResult result;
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
  static const int maxLastCalledNumbers = 3;
  static const double minCardFontSize = 12.0;
  static const double maxCardFontSize = 36.0;

  /// Colour candidates offered by the Marking Color sheet.
  static const List<int> markingColorValues = <int>[
    0xFFFF9800,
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

  /// Cartela number -> fewest marks needed for the selected pattern.
  final Map<int, int> _distanceCache = <int, int>{};

  /// Cards whose current win was already announced.
  final Set<int> _announcedWinCartelas = <int>{};

  /// Most recently marked numbers, newest first (at most three).
  final List<int> _lastCalledNumbers = <int>[];

  /// Serializes deferred mark writes so rapid taps persist in order.
  Future<void> _marksSaveChain = Future<void>.value();

  int _selectedModeIndex = CardStorage.noGameModeIndex;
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
  int get selectedModeIndex => _selectedModeIndex;
  GameMode? get selectedMode =>
      _selectedModeIndex >= 0 && _selectedModeIndex < GameMode.values.length
      ? GameMode.values[_selectedModeIndex]
      : null;
  Set<SortCondition> get sortConditions =>
      Set<SortCondition>.unmodifiable(_sortConditions);
  double get cardNumberFontSize => _cardNumberFontSize;
  Color get markingColor => _markingColor;
  bool get qrUnlocked => _qrUnlocked;
  String get languageCode => _languageCode;
  String get themeModeCode => _themeModeCode;

  /// The last three numbers marked by the player, newest first.
  List<int> get lastCalledNumbers => List<int>.unmodifiable(_lastCalledNumbers);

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
    final List<int> savedLastCalled = CardStorage.loadLastCalledNumbers();

    int modeIndex = CardStorage.loadSelectedGameMode();
    if (modeIndex != CardStorage.noGameModeIndex &&
        (modeIndex < 0 || modeIndex >= GameMode.values.length)) {
      modeIndex = CardStorage.noGameModeIndex;
    }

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

    _lastCalledNumbers
      ..clear()
      ..addAll(
        savedLastCalled
            .where(isNumberMarkedOnAnyCard)
            .take(maxLastCalledNumbers),
      );

    _selectedModeIndex = modeIndex;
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
    await CardStorage.saveLastCalledNumbers(_lastCalledNumbers);
  }

  void _queueMarksSave() {
    _marksSaveChain = _marksSaveChain.catchError((Object _) {}).then((_) async {
      await CardStorage.saveCardMarks(_marks);
      await CardStorage.saveLastCalledNumbers(_lastCalledNumbers);
    });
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
    final List<int> addedCartelaNumbers = <int>[];
    final List<int> alreadyActiveCartelaNumbers = <int>[];

    for (final int cartelaNo in cartelaNumbers) {
      if (existing.contains(cartelaNo)) {
        alreadyActiveCount++;
        alreadyActiveCartelaNumbers.add(cartelaNo);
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
      addedCartelaNumbers.add(cartelaNo);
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
      addedCartelaNumbers: List<int>.unmodifiable(addedCartelaNumbers),
      alreadyActiveCartelaNumbers: List<int>.unmodifiable(
        alreadyActiveCartelaNumbers,
      ),
    );
  }

  Future<void> deleteCard(BingoCard card) async {
    _cards.removeWhere((BingoCard c) => c.cartelaNo == card.cartelaNo);
    _marks.remove(card.cartelaNo);
    _winningCells.remove(card.cartelaNo);
    _distanceCache.remove(card.cartelaNo);
    _announcedWinCartelas.remove(card.cartelaNo);
    _lastCalledNumbers.removeWhere(
      (int number) => !isNumberMarkedOnAnyCard(number),
    );
    notifyListeners();
    await _saveSessionState();
  }

  Future<void> deleteAllCards() async {
    _cards.clear();
    _marks.clear();
    _winningCells.clear();
    _distanceCache.clear();
    _announcedWinCartelas.clear();
    _lastCalledNumbers.clear();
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
    final List<BingoCard> affected = <BingoCard>[];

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
        affected.add(card);
      }
    }

    if (affected.isNotEmpty) {
      _lastCalledNumbers.remove(value);
      if (!unmarkAll) {
        _lastCalledNumbers.insert(0, value);
        if (_lastCalledNumbers.length > maxLastCalledNumbers) {
          _lastCalledNumbers.removeRange(
            maxLastCalledNumbers,
            _lastCalledNumbers.length,
          );
        }
      }
    }

    // Only cards carrying this value changed, so re-evaluate just those.
    final List<CardWinAnnouncement> newWins = <CardWinAnnouncement>[];
    for (final BingoCard card in affected) {
      final CardWinAnnouncement? win = _recheckWin(card, silent: false);
      if (win != null) {
        newWins.add(win);
      }
    }

    // Keep mark/game-based sorting (Closest to Game, Least Marked) accurate.
    _applyCombinedSort();
    notifyListeners();
    _queueMarksSave();

    return ToggleNumberResult(
      value: value,
      isMarked: !unmarkAll,
      affectedCards: affected.length,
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

  /// Fewest additional marks this cartela needs to complete the selected
  /// winning pattern. Returns `-markedCount` when no game mode is selected, so
  /// the sort falls back to "most marked first".
  int distanceToGame(BingoCard card) {
    final GameMode? mode = selectedMode;
    if (mode == null) {
      return -markedCount(card);
    }
    final int? cached = _distanceCache[card.cartelaNo];
    if (cached != null) {
      return cached;
    }
    final Set<int> marks = _marks[card.cartelaNo] ?? const <int>{};
    final List<bool> grid = List<bool>.generate(
      BingoCard.cellCount,
      (int index) => index == BingoCard.freeCellIndex || marks.contains(index),
    );
    final int distance = GameEngine.remainingToWin(mode, marked: grid);
    _distanceCache[card.cartelaNo] = distance;
    return distance;
  }

  // ----------------------------- Win checks -------------------------------

  CardWinAnnouncement? _recheckWin(BingoCard card, {required bool silent}) {
    final GameMode? mode = selectedMode;
    if (mode == null) {
      _winningCells.remove(card.cartelaNo);
      _distanceCache.remove(card.cartelaNo);
      _announcedWinCartelas.remove(card.cartelaNo);
      return null;
    }

    final Set<int> marks = _marks[card.cartelaNo] ?? const <int>{};
    final List<bool> markedGrid = List<bool>.generate(
      BingoCard.cellCount,
      (int index) => marks.contains(index),
    );

    final WinCheckResult result = GameEngine.check(mode, marked: markedGrid);
    _distanceCache[card.cartelaNo] = result.remainingToWin;
    if (result.hasWin) {
      _winningCells[card.cartelaNo] = result.winningCells;
      final bool newlyAnnounced = _announcedWinCartelas.add(card.cartelaNo);
      if (newlyAnnounced && !silent) {
        return CardWinAnnouncement(card: card, result: result);
      }
      return null;
    }

    _winningCells.remove(card.cartelaNo);
    _announcedWinCartelas.remove(card.cartelaNo);
    return null;
  }

  List<CardWinAnnouncement> _recomputeAllWins({required bool silent}) {
    final List<CardWinAnnouncement> announcements = <CardWinAnnouncement>[];
    _distanceCache.clear();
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
    _lastCalledNumbers.clear();
    _recomputeAllWins(silent: true);
    // All cards return to equal marks; re-apply so any active mark sort resets.
    _applyCombinedSort();
    notifyListeners();
    await _saveSessionState();
  }

  // --------------------------- Settings & Sort ----------------------------

  Future<void> setGameMode(int index) async {
    final int normalized = index >= 0 && index < GameMode.values.length
        ? index
        : CardStorage.noGameModeIndex;
    _selectedModeIndex = normalized;
    _winningCells.clear();
    _announcedWinCartelas.clear();
    _recomputeAllWins(silent: true);
    // Closest to Game depends on the selected mode, so re-rank immediately.
    _applyCombinedSort();
    notifyListeners();

    if (normalized < 0) {
      await CardStorage.clearSelectedGameMode();
    } else {
      await CardStorage.saveSelectedGameMode(normalized);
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
    final Map<int, int> distances = <int, int>{};
    final Map<int, int> markCounts = <int, int>{};
    if (conditions.contains(SortCondition.closestToGame)) {
      for (final BingoCard card in _cards) {
        distances[card.cartelaNo] = distanceToGame(card);
      }
    }
    if (conditions.contains(SortCondition.leastMarked)) {
      for (final BingoCard card in _cards) {
        markCounts[card.cartelaNo] = markedCount(card);
      }
    }
    _cards.sort((BingoCard a, BingoCard b) {
      for (final SortCondition condition in conditions) {
        final int comparison = switch (condition) {
          SortCondition.cartelaNo => a.cartelaNo.compareTo(b.cartelaNo),
          SortCondition.closestToGame => distances[a.cartelaNo]!.compareTo(
            distances[b.cartelaNo]!,
          ),
          SortCondition.leastMarked => markCounts[a.cartelaNo]!.compareTo(
            markCounts[b.cartelaNo]!,
          ),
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
