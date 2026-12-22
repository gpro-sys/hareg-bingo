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
    GameMode.threeHorizontalLines => l10n.gameModeThreeHorizontalLines,
    GameMode.threeVerticalLines => l10n.gameModeThreeVerticalLines,
    GameMode.squaresAny => l10n.gameModeSquaresAny,
    GameMode.squaresTouchingFree => l10n.gameModeSquaresTouchingFree,
    GameMode.squaresNotTouchingFree => l10n.gameModeSquaresNotTouchingFree,
    GameMode.rectanglesAny => l10n.gameModeRectanglesAny,
    GameMode.rectanglesTouchingFree => l10n.gameModeRectanglesTouchingFree,
    GameMode.rectanglesNotTouchingFree =>
      l10n.gameModeRectanglesNotTouchingFree,
    GameMode.threeByFourRectangle => l10n.gameModeThreeByFourRectangle,
    GameMode.threeByThreeSquareBorder => l10n.gameModeThreeByThreeSquareBorder,
    GameMode.threeByThreeSquareAndThreeCorners =>
      l10n.gameModeThreeByThreeSquareAndThreeCorners,
    GameMode.fourSquares => l10n.gameModeFourSquares,
    GameMode.twoSquares => l10n.gameModeTwoSquares,
    GameMode.threeSquares => l10n.gameModeThreeSquares,
    GameMode.diagonal => l10n.gameModeDiagonal,
    GameMode.diagonalFromCenter => l10n.gameModeDiagonalFromCenter,
    GameMode.fourCorners => l10n.gameModeFourCorners,
    GameMode.allLines => l10n.gameModeAllLines,
    GameMode.fullHouse => l10n.gameModeFullHouse,
    GameMode.halfHouse => l10n.gameModeHalfHouse,
    GameMode.bigIsoscelesTriangle => l10n.gameModeBigIsoscelesTriangle,
    GameMode.bigRightAngleTriangle => l10n.gameModeBigRightAngleTriangle,
    GameMode.bigFilledYShape => l10n.gameModeBigFilledYShape,
    GameMode.twoRightAngleTriangles => l10n.gameModeTwoRightAngleTriangles,
    GameMode.twoTrianglesAndOneCorner => l10n.gameModeTwoTrianglesAndOneCorner,
    GameMode.oneTriangleAndTwoSquares => l10n.gameModeOneTriangleAndTwoSquares,
    GameMode.fourByFourRightAngleTriangle =>
      l10n.gameModeFourByFourRightAngleTriangle,
    GameMode.fourByFourTriangleAndSquare =>
      l10n.gameModeFourByFourTriangleAndSquare,
    GameMode.bigPlus => l10n.gameModeBigPlus,
    GameMode.bigX => l10n.gameModeBigX,
    GameMode.twoXsOverlapping => l10n.gameModeTwoXsOverlapping,
    GameMode.twoPlusNoOverlap => l10n.gameModeTwoPlusNoOverlap,
    GameMode.twoPlusAndTwoCorners => l10n.gameModeTwoPlusAndTwoCorners,
    GameMode.bigT => l10n.gameModeBigT,
    GameMode.twoTsNoOverlap => l10n.gameModeTwoTsNoOverlap,
    GameMode.bigH => l10n.gameModeBigH,
    GameMode.bigLHuggingL => l10n.gameModeBigLHuggingL,
    GameMode.twoSmallHsNoOverlap => l10n.gameModeTwoSmallHsNoOverlap,
    GameMode.bigYShape => l10n.gameModeBigYShape,
    GameMode.filledYAndOneCorner => l10n.gameModeFilledYAndOneCorner,
    GameMode.bigL => l10n.gameModeBigL,
    GameMode.bigIsoscelesAndSmallPlus => l10n.gameModeBigIsoscelesAndSmallPlus,
    GameMode.bigIsoscelesAndSmallT => l10n.gameModeBigIsoscelesAndSmallT,
    GameMode.bigIsoscelesAndSquare => l10n.gameModeBigIsoscelesAndSquare,
    GameMode.bigIsoscelesAndLine => l10n.gameModeBigIsoscelesAndLine,
    GameMode.isoTriangleAndTwoCorners => l10n.gameModeIsoTriangleAndTwoCorners,
    GameMode.isoTriangleAndThreeCorners =>
      l10n.gameModeIsoTriangleAndThreeCorners,
    GameMode.oneHAndOneSquare => l10n.gameModeOneHAndOneSquare,
    GameMode.oneHAndTwoSquares => l10n.gameModeOneHAndTwoSquares,
    GameMode.oneTAndTwoSquares => l10n.gameModeOneTAndTwoSquares,
    GameMode.twoSquaresAndOnePlus => l10n.gameModeTwoSquaresAndOnePlus,
    GameMode.rectangleAnd3x3Triangle => l10n.gameModeRectangleAnd3x3Triangle,
    GameMode.plusAnd3x3Triangle => l10n.gameModePlusAnd3x3Triangle,
    GameMode.lineAnd3x3Square => l10n.gameModeLineAnd3x3Square,
    GameMode.hAndPlus => l10n.gameModeHAndPlus,
    GameMode.hAndT => l10n.gameModeHAndT,
    GameMode.hAnd3x3Triangle => l10n.gameModeHAnd3x3Triangle,
    GameMode.oneHAndOneRectangle => l10n.gameModeOneHAndOneRectangle,
    GameMode.twoRectangles => l10n.gameModeTwoRectangles,
    GameMode.rectangleAndH => l10n.gameModeRectangleAndH,
    GameMode.twoRectanglesAndTwoCorners =>
      l10n.gameModeTwoRectanglesAndTwoCorners,
    GameMode.twoRectanglesAndOneCorner =>
      l10n.gameModeTwoRectanglesAndOneCorner,
    GameMode.oneHAndOneLine => l10n.gameModeOneHAndOneLine,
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
    GameMode.threeHorizontalLines => l10n.gameModeThreeHorizontalLinesDesc,
    GameMode.threeVerticalLines => l10n.gameModeThreeVerticalLinesDesc,
    GameMode.squaresAny => l10n.gameModeSquaresAnyDesc,
    GameMode.squaresTouchingFree => l10n.gameModeSquaresTouchingFreeDesc,
    GameMode.squaresNotTouchingFree => l10n.gameModeSquaresNotTouchingFreeDesc,
    GameMode.rectanglesAny => l10n.gameModeRectanglesAnyDesc,
    GameMode.rectanglesTouchingFree => l10n.gameModeRectanglesTouchingFreeDesc,
    GameMode.rectanglesNotTouchingFree =>
      l10n.gameModeRectanglesNotTouchingFreeDesc,
    GameMode.threeByFourRectangle => l10n.gameModeThreeByFourRectangleDesc,
    GameMode.threeByThreeSquareBorder =>
      l10n.gameModeThreeByThreeSquareBorderDesc,
    GameMode.threeByThreeSquareAndThreeCorners =>
      l10n.gameModeThreeByThreeSquareAndThreeCornersDesc,
    GameMode.fourSquares => l10n.gameModeFourSquaresDesc,
    GameMode.twoSquares => l10n.gameModeTwoSquaresDesc,
    GameMode.threeSquares => l10n.gameModeThreeSquaresDesc,
    GameMode.diagonal => l10n.gameModeDiagonalDesc,
    GameMode.diagonalFromCenter => l10n.gameModeDiagonalFromCenterDesc,
    GameMode.fourCorners => l10n.gameModeFourCornersDesc,
    GameMode.allLines => l10n.gameModeAllLinesDesc,
    GameMode.fullHouse => l10n.gameModeFullHouseDesc,
    GameMode.halfHouse => l10n.gameModeHalfHouseDesc,
    GameMode.bigIsoscelesTriangle => l10n.gameModeBigIsoscelesTriangleDesc,
    GameMode.bigRightAngleTriangle => l10n.gameModeBigRightAngleTriangleDesc,
    GameMode.bigFilledYShape => l10n.gameModeBigFilledYShapeDesc,
    GameMode.twoRightAngleTriangles => l10n.gameModeTwoRightAngleTrianglesDesc,
    GameMode.twoTrianglesAndOneCorner =>
      l10n.gameModeTwoTrianglesAndOneCornerDesc,
    GameMode.oneTriangleAndTwoSquares =>
      l10n.gameModeOneTriangleAndTwoSquaresDesc,
    GameMode.fourByFourRightAngleTriangle =>
      l10n.gameModeFourByFourRightAngleTriangleDesc,
    GameMode.fourByFourTriangleAndSquare =>
      l10n.gameModeFourByFourTriangleAndSquareDesc,
    GameMode.bigPlus => l10n.gameModeBigPlusDesc,
    GameMode.bigX => l10n.gameModeBigXDesc,
    GameMode.twoXsOverlapping => l10n.gameModeTwoXsOverlappingDesc,
    GameMode.twoPlusNoOverlap => l10n.gameModeTwoPlusNoOverlapDesc,
    GameMode.twoPlusAndTwoCorners => l10n.gameModeTwoPlusAndTwoCornersDesc,
    GameMode.bigT => l10n.gameModeBigTDesc,
    GameMode.twoTsNoOverlap => l10n.gameModeTwoTsNoOverlapDesc,
    GameMode.bigH => l10n.gameModeBigHDesc,
    GameMode.bigLHuggingL => l10n.gameModeBigLHuggingLDesc,
    GameMode.twoSmallHsNoOverlap => l10n.gameModeTwoSmallHsNoOverlapDesc,
    GameMode.bigYShape => l10n.gameModeBigYShapeDesc,
    GameMode.filledYAndOneCorner => l10n.gameModeFilledYAndOneCornerDesc,
    GameMode.bigL => l10n.gameModeBigLDesc,
    GameMode.bigIsoscelesAndSmallPlus =>
      l10n.gameModeBigIsoscelesAndSmallPlusDesc,
    GameMode.bigIsoscelesAndSmallT => l10n.gameModeBigIsoscelesAndSmallTDesc,
    GameMode.bigIsoscelesAndSquare => l10n.gameModeBigIsoscelesAndSquareDesc,
    GameMode.bigIsoscelesAndLine => l10n.gameModeBigIsoscelesAndLineDesc,
    GameMode.isoTriangleAndTwoCorners =>
      l10n.gameModeIsoTriangleAndTwoCornersDesc,
    GameMode.isoTriangleAndThreeCorners =>
      l10n.gameModeIsoTriangleAndThreeCornersDesc,
    GameMode.oneHAndOneSquare => l10n.gameModeOneHAndOneSquareDesc,
    GameMode.oneHAndTwoSquares => l10n.gameModeOneHAndTwoSquaresDesc,
    GameMode.oneTAndTwoSquares => l10n.gameModeOneTAndTwoSquaresDesc,
    GameMode.twoSquaresAndOnePlus => l10n.gameModeTwoSquaresAndOnePlusDesc,
    GameMode.rectangleAnd3x3Triangle =>
      l10n.gameModeRectangleAnd3x3TriangleDesc,
    GameMode.plusAnd3x3Triangle => l10n.gameModePlusAnd3x3TriangleDesc,
    GameMode.lineAnd3x3Square => l10n.gameModeLineAnd3x3SquareDesc,
    GameMode.hAndPlus => l10n.gameModeHAndPlusDesc,
    GameMode.hAndT => l10n.gameModeHAndTDesc,
    GameMode.hAnd3x3Triangle => l10n.gameModeHAnd3x3TriangleDesc,
    GameMode.oneHAndOneRectangle => l10n.gameModeOneHAndOneRectangleDesc,
    GameMode.twoRectangles => l10n.gameModeTwoRectanglesDesc,
    GameMode.rectangleAndH => l10n.gameModeRectangleAndHDesc,
    GameMode.twoRectanglesAndTwoCorners =>
      l10n.gameModeTwoRectanglesAndTwoCornersDesc,
    GameMode.twoRectanglesAndOneCorner =>
      l10n.gameModeTwoRectanglesAndOneCornerDesc,
    GameMode.oneHAndOneLine => l10n.gameModeOneHAndOneLineDesc,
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
