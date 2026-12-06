/// Localization helpers shared across the app.
///
/// Re-exports the generated [AppLocalizations] so screens can import a single
/// file, and provides localized labels for the enums that keep English
/// identifiers in the domain layer.
library;

import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'package:flutter/material.dart' show MaterialLocalizations;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../controllers/bingo_controller.dart';
import '../logic/game_engine.dart';
import '../services/card_storage.dart';
import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

/// Language codes supported by the in-app picker, in display order.
const List<String> appLanguageCodes = CardStorage.supportedLanguageCodes;

/// Localized display name for a language [code].
String languageName(AppLocalizations l10n, String code) => switch (code) {
  'ti' => l10n.languageTigrinya,
  'am' => l10n.languageAmharic,
  _ => l10n.languageEnglish,
};

/// Localized labels for the "Sorting Mode" conditions.
extension SortConditionL10nX on SortCondition {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    SortCondition.cartelaNo => l10n.sortCartelaNo,
    SortCondition.closestToGame => l10n.sortClosestToGame,
    SortCondition.leastMarked => l10n.sortLeastMarked,
  };
}

/// Localized labels/descriptions for the win patterns.
extension GameModeL10nX on GameMode {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    GameMode.horizontalAny => l10n.gameModeHorizontalAny,
    GameMode.horizontalTouchingFree => l10n.gameModeHorizontalTouchingFree,
    GameMode.horizontalNotTouchingFree =>
      l10n.gameModeHorizontalNotTouchingFree,
    GameMode.verticalAny => l10n.gameModeVerticalAny,
    GameMode.verticalTouchingFree => l10n.gameModeVerticalTouchingFree,
    GameMode.verticalNotTouchingFree => l10n.gameModeVerticalNotTouchingFree,
    GameMode.squaresAny => l10n.gameModeSquaresAny,
    GameMode.squaresTouchingFree => l10n.gameModeSquaresTouchingFree,
    GameMode.squaresNotTouchingFree => l10n.gameModeSquaresNotTouchingFree,
    GameMode.rectanglesAny => l10n.gameModeRectanglesAny,
    GameMode.rectanglesTouchingFree => l10n.gameModeRectanglesTouchingFree,
    GameMode.rectanglesNotTouchingFree =>
      l10n.gameModeRectanglesNotTouchingFree,
    GameMode.diagonal => l10n.gameModeDiagonal,
    GameMode.fourCorners => l10n.gameModeFourCorners,
    GameMode.allLines => l10n.gameModeAllLines,
    GameMode.fullHouse => l10n.gameModeFullHouse,
  };

  String localizedDescription(AppLocalizations l10n) => switch (this) {
    GameMode.horizontalAny => l10n.gameModeHorizontalAnyDesc,
    GameMode.horizontalTouchingFree => l10n.gameModeHorizontalTouchingFreeDesc,
    GameMode.horizontalNotTouchingFree =>
      l10n.gameModeHorizontalNotTouchingFreeDesc,
    GameMode.verticalAny => l10n.gameModeVerticalAnyDesc,
    GameMode.verticalTouchingFree => l10n.gameModeVerticalTouchingFreeDesc,
    GameMode.verticalNotTouchingFree =>
      l10n.gameModeVerticalNotTouchingFreeDesc,
    GameMode.squaresAny => l10n.gameModeSquaresAnyDesc,
    GameMode.squaresTouchingFree => l10n.gameModeSquaresTouchingFreeDesc,
    GameMode.squaresNotTouchingFree => l10n.gameModeSquaresNotTouchingFreeDesc,
    GameMode.rectanglesAny => l10n.gameModeRectanglesAnyDesc,
    GameMode.rectanglesTouchingFree => l10n.gameModeRectanglesTouchingFreeDesc,
    GameMode.rectanglesNotTouchingFree =>
      l10n.gameModeRectanglesNotTouchingFreeDesc,
    GameMode.diagonal => l10n.gameModeDiagonalDesc,
    GameMode.fourCorners => l10n.gameModeFourCornersDesc,
    GameMode.allLines => l10n.gameModeAllLinesDesc,
    GameMode.fullHouse => l10n.gameModeFullHouseDesc,
  };
}

/// Delegates for [MaterialApp], with an English fallback for Tigrinya.
///
/// Flutter ships Material/Cupertino translations for Amharic but not (yet) for
/// Tigrinya. The small delegates below keep framework chrome working for `ti`
/// without affecting the app's own generated Tigrinya messages.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
      _TigrinyaMaterialLocalizationsDelegate(),
      _TigrinyaCupertinoLocalizationsDelegate(),
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ];

class _TigrinyaMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _TigrinyaMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ti';

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      GlobalMaterialLocalizations.delegate.load(const Locale('en'));

  @override
  bool shouldReload(
    covariant LocalizationsDelegate<MaterialLocalizations> old,
  ) => false;
}

class _TigrinyaCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _TigrinyaCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ti';

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      GlobalCupertinoLocalizations.delegate.load(const Locale('en'));

  @override
  bool shouldReload(
    covariant LocalizationsDelegate<CupertinoLocalizations> old,
  ) => false;
}
