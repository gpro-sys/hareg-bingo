/// Central state controller for Hareg Bingo.
library;

import 'package:flutter/material.dart';

import '../logic/game_engine.dart';
import '../models/bingo_ball.dart';
import '../models/bingo_call.dart';
import '../models/bingo_card.dart';
import '../services/card_storage.dart';

/// Sorting conditions selectable in the Sorting Mode sheet; several may be
/// combined (applied in selection order).
enum SortCondition { cartelaNo, mostMarked, leastMarked, mostLinked }

extension SortConditionX on SortCondition {
  String get label => switch (this) {
        SortCondition.cartelaNo => 'Cartela No',
        SortCondition.mostMarked => 'Most Marked',
        SortCondition.leastMarked => 'Least Marked',
        SortCondition.mostLinked => 'Most Called',
      };

  String get shortCode => switch (this) {
        SortCondition.cartelaNo => 'CART',
        SortCondition.mostMarked => 'MARK',
        SortCondition.leastMarked => 'LMRK',
        SortCondition.mostLinked => 'LNKS',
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
  });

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

/// Result of drawing the next ball in Caller Mode.
class CallBallResult {
  const CallBallResult({
    this.ball,
    required this.noGameSelected,
    required this.exhausted,
  });

  final BingoBall? ball;
  final bool noGameSelected;
  final bool exhausted;
}

/// Holds active cards, cross-card marks, win states, caller history, and preferences.
class BingoController extends ChangeNotifier {
  BingoController({
    Future<List<BingoCard>> Function()? libraryLoader,
    BingoDrawer Function()? drawerFactory,
  })  : _libraryLoader = libraryLoader ?? CardLibraryLoader.loadPregenerated,
        _drawerFactory = drawerFactory ?? BingoDrawer.standard {
    _drawer = _drawerFactory();
  }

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
  final BingoDrawer Function() _drawerFactory;

  Map<int, BingoCard>? _libraryByCartela;
  bool _isLoadingLibrary = false;
  List<BingoCard> _cards = <BingoCard>[];

  /// Cartela number -> marked cell indexes (FREE centre included).
  final Map<int, Set<int>> _marks = <int, Set<int>>{};

  /// Cartela number -> completed pattern cells (gold highlight).
  final Map<int, List<int>> _winningCells = <int, List<int>>{};

  /// Cards whose current win was already announced.
  final Set<int> _announcedWinCartelas = <int>{};

  final Set<int> _calledNumbers = <int>{};
  final List<BingoBall> _recentBalls = <BingoBall>[];
  BingoBall? _currentBall;
  late BingoDrawer _drawer;

  int _selectedModeIndex = CardStorage.noGameModeIndex;
  Set<SortCondition> _sortConditions = <SortCondition>{};
  double _cardNumberFontSize = CardStorage.defaultCardNumberFontSize;
  Color _markingColor = const Color(CardStorage.defaultMarkingColorValue);
  bool _qrUnlocked = false;
  bool _callerModeEnabled = false;

  List<BingoCard> get cards => List<BingoCard>.unmodifiable(_cards);
  bool get isLoadingLibrary => _isLoadingLibrary;
  Set<int> get calledNumbers => Set<int>.unmodifiable(_calledNumbers);
  List<BingoBall> get recentBalls => List<BingoBall>.unmodifiable(_recentBalls);
  BingoBall? get currentBall => _currentBall;
  int get calledCount => _drawer.calledCount;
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
  bool get callerModeEnabled => _callerModeEnabled;

  int get winningCardsCount => _winningCells.length;

  bool get hasRoundProgress =>
      _drawer.calledCount > 0 ||
      _cards.any((BingoCard card) => markedCount(card) > 0);

  Set<int> marksFor(int cartelaNo) =>
      Set<int>.unmodifiable(_marks[cartelaNo] ?? const <int>{});

  List<int> winningCellsFor(int cartelaNo) =>
      _winningCells[cartelaNo] ?? const <int>[];

  String get gameTypeLabel =>
      selectedMode?.label ?? 'No game';

  // ------------------------------ Load / Save -----------------------------

  /// Restores persisted cards, marks, caller history, and user preferences.
  /// Returns an error message if any persisted card failed validation.
  Future<String?> loadState() async {
    final ({List<BingoCard> cards, int? firstBrokenCartela}) parsed =
        _parseSavedCards(CardStorage.loadActiveCardsRaw());
    final Map<int, Set<int>> savedMarks = CardStorage.loadCardMarks();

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
    final bool callerModeEnabled = CardStorage.loadCallerModeEnabled();
    final List<String> sortNames = CardStorage.loadSortConditions();

    final List<BingoBall> history = <BingoBall>[
      for (final List<int> pair in CardStorage.loadCalledBalls())
        if (pair.length == 2 &&
            pair[0] >= 0 &&
            pair[0] < BingoLetter.values.length &&
            pair[1] >= 1 &&
            pair[1] <= 75)
          BingoBall(letter: BingoLetter.values[pair[0]], number: pair[1]),
    ];
    final BingoDrawer restoredDrawer = _drawerFactory()..preloadHistory(history);

    final Set<SortCondition> restoredSort = <SortCondition>{
      for (final String name in sortNames)
        if (_sortConditionByName(name) != null) _sortConditionByName(name)!,
    };

    _cards = parsed.cards;
    _marks
      ..clear()
      ..addAll(savedMarks);
    for (final BingoCard card in _cards) {
      final Set<int> cardMarks =
          _marks.putIfAbsent(card.cartelaNo, () => <int>{});
      cardMarks.add(BingoCard.freeCellIndex);
    }

    _drawer = restoredDrawer;
    _calledNumbers
      ..clear()
      ..addAll(<int>[for (final BingoBall ball in restoredDrawer.history) ball.number]);
    _syncCallerHistoryView();

    _selectedModeIndex = modeIndex;
    _cardNumberFontSize = fontSize;
    _markingColor = markingColor;
    _qrUnlocked = qrUnlocked;
    _callerModeEnabled = callerModeEnabled;
    _sortConditions = restoredSort;

    _winningCells.clear();
    _announcedWinCartelas.clear();
    _recomputeAllWins(silent: true);
    _applyCombinedSort();
    notifyListeners();

    if (parsed.firstBrokenCartela != null) {
      return 'Error parsing card ${parsed.firstBrokenCartela}';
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
    await CardStorage.saveCalledBalls(_drawer.history);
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
          final bool changed =
              unmarkAll ? marks.remove(index) : marks.add(index);
          if (changed) {
            touchedCard = true;
          }
        }
      }
      if (touchedCard) {
        affectedCards++;
      }
    }

    final List<CardWinAnnouncement> newWins =
        _recomputeAllWins(silent: false);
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
        if (index != BingoCard.freeCellIndex &&
            card.numbers[index] == value) {
          return true;
        }
      }
    }
    return false;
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

  int calledLinkCount(BingoCard card) {
    int count = 0;
    for (int index = 0; index < BingoCard.cellCount; index++) {
      if (index == BingoCard.freeCellIndex) {
        continue;
      }
      if (_calledNumbers.contains(card.numbers[index])) {
        count++;
      }
    }
    return count;
  }

  String cardStatText(BingoCard card) {
    final int marked = markedCount(card);
    return _winningCells.containsKey(card.cartelaNo)
        ? 'BINGO'
        : '$marked/24';
  }

  // ----------------------------- Win checks -------------------------------

  CardWinAnnouncement? _recheckWin(BingoCard card, {required bool silent}) {
    final GameMode? mode = selectedMode;
    if (mode == null) {
      _winningCells.remove(card.cartelaNo);
      _announcedWinCartelas.remove(card.cartelaNo);
      return null;
    }

    final Set<int> marks = _marks[card.cartelaNo] ?? const <int>{};
    final List<bool> markedGrid = List<bool>.generate(
      BingoCard.cellCount,
      (int index) => marks.contains(index),
    );
    final WinCheckResult result = GameEngine.check(mode, marked: markedGrid);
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
    for (final BingoCard card in _cards) {
      final CardWinAnnouncement? win = _recheckWin(card, silent: silent);
      if (win != null) {
        announcements.add(win);
      }
    }
    return announcements;
  }

  // ------------------------------- Caller ---------------------------------

  CallBallResult callNext() {
    final bool noGame = _selectedModeIndex < 0;
    final BingoBall? ball = _drawer.drawNext();
    if (ball == null) {
      return CallBallResult(
        ball: null,
        noGameSelected: noGame,
        exhausted: true,
      );
    }

    _calledNumbers.add(ball.number);
    _syncCallerHistoryView();
    notifyListeners();
    _saveSessionState();

    return CallBallResult(
      ball: ball,
      noGameSelected: noGame,
      exhausted: false,
    );
  }

  BingoBall? undoCall() {
    final BingoBall? undone = _drawer.undoLast();
    if (undone == null) {
      return null;
    }

    _calledNumbers.remove(undone.number);
    _syncCallerHistoryView();
    notifyListeners();
    _saveSessionState();
    return undone;
  }

  void _syncCallerHistoryView() {
    final List<BingoBall> history = _drawer.history;
    _currentBall = history.isEmpty ? null : history.last;
    _recentBalls
      ..clear()
      ..addAll(history.reversed.take(maxRecentBalls));
  }

  Future<void> resetRound() async {
    for (final Set<int> marks in _marks.values) {
      marks
        ..clear()
        ..add(BingoCard.freeCellIndex);
    }
    _winningCells.clear();
    _announcedWinCartelas.clear();
    _drawer = _drawerFactory();
    _recentBalls.clear();
    _calledNumbers.clear();
    _currentBall = null;
    _recomputeAllWins(silent: true);
    notifyListeners();
    await _saveSessionState();
  }

  // --------------------------- Settings & Sort ----------------------------

  Future<void> setCallerModeEnabled(bool enabled) async {
    if (_callerModeEnabled == enabled) {
      return;
    }
    _callerModeEnabled = enabled;
    notifyListeners();
    await CardStorage.saveCallerModeEnabled(enabled);
  }

  Future<void> setGameMode(int index) async {
    final int normalized =
        index >= 0 && index < GameMode.values.length
            ? index
            : CardStorage.noGameModeIndex;
    _selectedModeIndex = normalized;
    _winningCells.clear();
    _announcedWinCartelas.clear();
    _recomputeAllWins(silent: true);
    notifyListeners();

    if (normalized < 0) {
      await CardStorage.clearSelectedGameMode();
    } else {
      await CardStorage.saveSelectedGameMode(normalized);
    }
  }

  Future<void> applySortConditions(Set<SortCondition> conditions) async {
    _sortConditions = <SortCondition>{...conditions};
    _applyCombinedSort();
    notifyListeners();
    await CardStorage.saveSortConditions(
      <String>[for (final SortCondition c in _sortConditions) c.name],
    );
  }

  void _applyCombinedSort() {
    if (_sortConditions.isEmpty) {
      return;
    }
    final List<SortCondition> conditions = _sortConditions.toList();
    _cards.sort((BingoCard a, BingoCard b) {
      for (final SortCondition condition in conditions) {
        final int comparison = switch (condition) {
          SortCondition.cartelaNo => a.cartelaNo.compareTo(b.cartelaNo),
          SortCondition.mostMarked =>
            markedCount(b).compareTo(markedCount(a)),
          SortCondition.leastMarked =>
            markedCount(a).compareTo(markedCount(b)),
          SortCondition.mostLinked =>
            calledLinkCount(b).compareTo(calledLinkCount(a)),
        };
        if (comparison != 0) {
          return comparison;
        }
      }
      return a.cartelaNo.compareTo(b.cartelaNo);
    });
  }

  SortCondition? _sortConditionByName(String name) {
    for (final SortCondition condition in SortCondition.values) {
      if (condition.name == name) {
        return condition;
      }
    }
    return null;
  }

  Future<void> setCardNumberFontSize(double size) async {
    final double clamped =
        size.clamp(minCardFontSize, maxCardFontSize).toDouble();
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
}
