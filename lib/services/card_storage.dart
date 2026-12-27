/// Loading and persistence of the bingo card library plus session state.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/bingo_ball.dart';
import '../models/bingo_card.dart';

/// Path of the pre-generated card asset shipped inside the APK.
const String kPregeneratedAssetPath = 'assets/data/bingo_cards.json';

/// Decodes the shipped `assets/data/bingo_cards.json` asset.
///
/// Each entry is `{"id":1,"cartela_no":1,"bingo_numbers":[24 values]}` where
/// the values are the flat row-major grid with the FREE centre omitted.
class CardLibraryLoader {
  const CardLibraryLoader._();

  /// Loads and decodes the whole pre-generated library (20,000 cards)
  /// off the main UI isolate when supported by the platform.
  static Future<List<BingoCard>> loadPregenerated() async {
    final String raw = await rootBundle.loadString(kPregeneratedAssetPath);
    return compute(parsePregenerated, raw);
  }

  /// Deserialises the asset payload; kept static to allow reuse in tests.
  static List<BingoCard> parsePregenerated(String raw) {
    final Object? decoded = jsonDecode(raw);
    if (decoded is! List<dynamic>) {
      throw const FormatException(
        'bingo_cards.json must be a JSON array of cards',
      );
    }
    return <BingoCard>[
      for (final dynamic entry in decoded)
        BingoCard.fromJson(entry as Map<String, dynamic>),
    ];
  }
}

/// SharedPreferences-backed persistence for the whole app state.
///
/// Keys mirror the reference application where its names were observable
/// (`qr_unlocked`); the remaining keys follow snake_case as in the original.
class CardStorage {
  const CardStorage._();

  static SharedPreferences _prefs = _uninitialized();

  static const String kActiveCards = 'active_cards';
  static const String kCardMarks = 'card_marks';
  static const String kLastCalledNumbers = 'last_called_numbers';
  static const String kSelectedGameMode = 'selected_game_mode';
  static const String kSelectedGameModes = 'selected_game_modes';
  static const String kCardNumberFontSize = 'card_number_font_size';
  static const String kMarkingColor = 'marking_color';
  static const String kQrUnlocked = 'qr_unlocked';
  static const String kCalledBalls = 'called_balls';
  static const String kSortConditions = 'sort_conditions';
  static const String kLanguageCode = 'language_code';
  static const String kThemeMode = 'theme_mode';

  /// Default card-number font size used when nothing was saved.
  static const double defaultCardNumberFontSize = 18.0;

  /// Default marking colour (material orange).
  static const int defaultMarkingColorValue = 0xFFFF9800;

  /// Marker,-1 for the game-type selector meaning `No game`.
  static const int noGameModeIndex = -1;

  /// Language codes offered by the picker, in display order.
  static const List<String> supportedLanguageCodes = <String>['en', 'ti', 'am'];

  /// Fallback language code when nothing (or an unknown code) was persisted.
  static const String defaultLanguageCode = 'ti';

  /// Theme modes offered by the picker, in display order.
  static const List<String> supportedThemeModeCodes = <String>[
    'system',
    'light',
    'dark',
  ];

  /// Follow the phone's light/dark setting until the player chooses a theme.
  static const String defaultThemeModeCode = 'system';

  static SharedPreferences _uninitialized() {
    throw StateError('CardStorage.setup() has not completed yet');
  }

  /// Await once from `main()` before the first synchronous read.
  static Future<void> setup() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Object? _tryDecodeJson(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }

  // ----------------------------- Active cards -----------------------------

  /// Saved cards as asset-layout map entries (24-value arrays).
  static List<Map<String, dynamic>> loadActiveCardsRaw() {
    final Object? decoded = _tryDecodeJson(_prefs.getString(kActiveCards));
    if (decoded is! List<dynamic>) {
      return const <Map<String, dynamic>>[];
    }
    return <Map<String, dynamic>>[
      for (final dynamic entry in decoded)
        if (entry is Map<dynamic, dynamic>) Map<String, dynamic>.from(entry),
    ];
  }

  static Future<void> saveActiveCards(List<BingoCard> cards) async {
    if (cards.isEmpty) {
      await _prefs.remove(kActiveCards);
      return;
    }
    await _prefs.setString(
      kActiveCards,
      jsonEncode(<Map<String, dynamic>>[
        for (final BingoCard card in cards) card.toJson(),
      ]),
    );
  }

  // ------------------------------- Marks ----------------------------------

  /// Cartela number -> set of marked cell indexes.
  static Map<int, Set<int>> loadCardMarks() {
    final Object? decoded = _tryDecodeJson(_prefs.getString(kCardMarks));
    if (decoded is! Map<dynamic, dynamic>) {
      return const <int, Set<int>>{};
    }
    final Map<int, Set<int>> result = <int, Set<int>>{};
    for (final MapEntry<dynamic, dynamic> entry in decoded.entries) {
      final int? cartelaNo = int.tryParse('${entry.key}');
      if (cartelaNo == null ||
          cartelaNo <= 0 ||
          entry.value is! List<dynamic>) {
        continue;
      }
      final Set<int> cells = <int>{};
      for (final dynamic cell in entry.value as List<dynamic>) {
        if (cell is num) {
          final int index = cell.toInt();
          if (index >= 0 && index < BingoCard.cellCount) {
            cells.add(index);
          }
        }
      }
      result[cartelaNo] = cells;
    }
    return result;
  }

  static Future<void> saveCardMarks(Map<int, Set<int>> marks) async {
    if (marks.isEmpty) {
      await _prefs.remove(kCardMarks);
      return;
    }
    await _prefs.setString(
      kCardMarks,
      jsonEncode(<String, List<int>>{
        for (final MapEntry<int, Set<int>> entry in marks.entries)
          '${entry.key}': entry.value.toList(growable: false),
      }),
    );
  }

  // --------------------------- Last called --------------------------------

  /// Most recently marked numbers, newest first. Invalid entries are skipped.
  static List<int> loadLastCalledNumbers() {
    final Object? decoded = _tryDecodeJson(
      _prefs.getString(kLastCalledNumbers),
    );
    if (decoded is! List<dynamic>) {
      return const <int>[];
    }
    final List<int> values = <int>[];
    for (final dynamic item in decoded) {
      if (item is! num) {
        continue;
      }
      final int value = item.toInt();
      if (value >= 1 && value <= 75 && !values.contains(value)) {
        values.add(value);
      }
    }
    return values;
  }

  static Future<void> saveLastCalledNumbers(List<int> numbers) async {
    if (numbers.isEmpty) {
      await _prefs.remove(kLastCalledNumbers);
      return;
    }
    await _prefs.setString(kLastCalledNumbers, jsonEncode(numbers));
  }

  // ------------------------------ Session ---------------------------------

  static int loadSelectedGameMode() {
    final int? stored = _prefs.getInt(kSelectedGameMode);
    if (stored != null) {
      return stored;
    }
    // Migrate the previous multi-pattern list by keeping its first entry.
    final List<String>? legacyList = _prefs.getStringList(kSelectedGameModes);
    if (legacyList != null) {
      for (final String raw in legacyList) {
        final int? value = int.tryParse(raw);
        if (value != null) {
          return value;
        }
      }
    }
    return noGameModeIndex;
  }

  static Future<void> saveSelectedGameMode(int index) async {
    await _prefs.setInt(kSelectedGameMode, index);
    await _prefs.remove(kSelectedGameModes);
  }

  static Future<void> clearSelectedGameMode() async {
    await _prefs.remove(kSelectedGameMode);
    await _prefs.remove(kSelectedGameModes);
  }

  static double loadCardNumberFontSize() =>
      _prefs.getDouble(kCardNumberFontSize) ?? defaultCardNumberFontSize;

  static Future<void> saveCardNumberFontSize(double size) async {
    await _prefs.setDouble(kCardNumberFontSize, size);
  }

  static int loadMarkingColor() =>
      _prefs.getInt(kMarkingColor) ?? defaultMarkingColorValue;

  static Future<void> saveMarkingColor(int value) async {
    await _prefs.setInt(kMarkingColor, value);
  }

  static bool loadQrUnlocked() => _prefs.getBool(kQrUnlocked) ?? false;

  static Future<void> saveQrUnlocked(bool unlocked) async {
    await _prefs.setBool(kQrUnlocked, unlocked);
  }

  static List<String> loadSortConditions() =>
      _prefs.getStringList(kSortConditions) ?? const <String>[];

  static Future<void> saveSortConditions(List<String> conditions) async {
    if (conditions.isEmpty) {
      await _prefs.remove(kSortConditions);
      return;
    }
    await _prefs.setStringList(kSortConditions, conditions);
  }

  // ------------------------------ Language --------------------------------

  static String loadLanguageCode() =>
      _prefs.getString(kLanguageCode) ?? defaultLanguageCode;

  static Future<void> saveLanguageCode(String code) async {
    await _prefs.setString(kLanguageCode, code);
  }

  // -------------------------------- Theme ---------------------------------

  static String loadThemeModeCode() {
    final String? saved = _prefs.getString(kThemeMode);
    return supportedThemeModeCodes.contains(saved)
        ? saved!
        : defaultThemeModeCode;
  }

  static Future<void> saveThemeModeCode(String code) async {
    await _prefs.setString(kThemeMode, code);
  }

  /// Draw history as `[letterIndex, number]` pairs.
  static List<List<int>> loadCalledBalls() {
    final Object? decoded = _tryDecodeJson(_prefs.getString(kCalledBalls));
    if (decoded is! List<dynamic>) {
      return const <List<int>>[];
    }
    return <List<int>>[
      for (final dynamic pair in decoded)
        if (pair is List<dynamic> &&
            pair.length == 2 &&
            pair[0] is num &&
            pair[1] is num)
          <int>[(pair[0] as num).toInt(), (pair[1] as num).toInt()],
    ];
  }

  static Future<void> saveCalledBalls(List<BingoBall> balls) async {
    if (balls.isEmpty) {
      await _prefs.remove(kCalledBalls);
      return;
    }
    await _prefs.setString(
      kCalledBalls,
      jsonEncode(<List<int>>[
        for (final BingoBall ball in balls)
          <int>[ball.letter.index, ball.number],
      ]),
    );
  }
}
