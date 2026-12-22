// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hareg Bingo';

  @override
  String get cancel => 'Cancel';

  @override
  String get apply => 'Apply';

  @override
  String get delete => 'Delete';

  @override
  String get add => 'Add';

  @override
  String get deleteAll => 'Delete all';

  @override
  String get resetMarks => 'Reset Marks';

  @override
  String get unlock => 'Unlock';

  @override
  String get sortingModeTitle => 'Sorting Mode';

  @override
  String get sortingModeHint =>
      'Combine multiple conditions; applied in selection order.\nClosest to Game uses the selected game mode (falls back to most marked when no game is selected).';

  @override
  String sortedBy(String conditions) {
    return 'Sorted by $conditions';
  }

  @override
  String get sortCartelaNo => 'Cartela No';

  @override
  String get sortClosestToGame => 'Closest to Game';

  @override
  String get sortLeastMarked => 'Least Marked';

  @override
  String get cardNumberFontSizeTitle => 'Card Number Font Size';

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String get resetToDefault => 'Reset to default';

  @override
  String pxValue(String value) {
    return '$value px';
  }

  @override
  String get markingColorTitle => 'Marking Color';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTigrinya => 'Tigrinya';

  @override
  String get languageAmharic => 'Amharic';

  @override
  String get tooltipSortingMode => 'Sorting Mode';

  @override
  String get tooltipMoreOptions => 'More options';

  @override
  String get menuAddCards => 'Add bingo card(s)';

  @override
  String get menuQuickMark => 'Quick mark (1–75)';

  @override
  String get menuResetGame => 'Reset game';

  @override
  String get menuQr => 'Card numbers QR';

  @override
  String get menuFontSize => 'Card number font size';

  @override
  String get menuMarkingColor => 'Marking color';

  @override
  String get menuDeleteAll => 'Delete all cards';

  @override
  String get menuLanguage => 'Language';

  @override
  String get menuTheme => 'Appearance';

  @override
  String get themeTitle => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get moreTitle => 'More options';

  @override
  String get sectionGame => 'Game';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get sectionDanger => 'Danger zone';

  @override
  String get longPressRemoveHint => 'Long-press a cartela to remove it.';

  @override
  String get menuSort => 'Sort cartelas';

  @override
  String sortRulesCount(int count) {
    return '$count rules';
  }

  @override
  String get selectWinPattern => 'Select win pattern';

  @override
  String get gameModeSheetTitle => 'Select Win Patterns';

  @override
  String get gameModeMultiHint =>
      'Select one or more patterns. A cartela wins when any selected pattern is complete.';

  @override
  String get noGame => 'No game';

  @override
  String get noGameDescription => 'Disable win detection';

  @override
  String get noGamePattern => 'No game pattern';

  @override
  String winningCount(int count) {
    return '$count Winning';
  }

  @override
  String nearWinCount(int count) {
    return 'Near win: $count';
  }

  @override
  String winPatternsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Win Patterns',
      one: '1 Win Pattern',
    );
    return '$_temp0';
  }

  @override
  String cartelaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartelas',
      one: '1 cartela',
    );
    return '$_temp0';
  }

  @override
  String bingoCount(int count) {
    return '$count BINGO';
  }

  @override
  String get syncedTap => 'Synced tap across cards';

  @override
  String get emptyTitle => 'Select Your Cartelas';

  @override
  String get emptyBody =>
      'Add one or more cartela numbers (1–20000). Marking a number on any cartela automatically marks it across all your active cartelas.';

  @override
  String get addCardsButton => 'Add Bingo Card(s)';

  @override
  String get addCardsShort => 'Add Cards';

  @override
  String get newRoundShort => 'New Round';

  @override
  String get markNumberShort => 'Mark #';

  @override
  String get done => 'Done';

  @override
  String get quickMarkTitle => 'Quick Mark (1–75)';

  @override
  String get quickMarkHint =>
      'Tap a number to mark or unmark it across your cartelas. The sheet closes after each pick.';

  @override
  String numberNotOnCartelas(int number) {
    return 'Number $number is not on your cartelas.';
  }

  @override
  String letterNumbersTitle(String letter) {
    return '$letter Numbers';
  }

  @override
  String toGo(int count) {
    return '$count to go';
  }

  @override
  String get celebrationTapHint => 'Tap to continue';

  @override
  String addedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count cartelas',
      one: 'Added 1 cartela',
    );
    return '$_temp0';
  }

  @override
  String alreadyActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count already active',
      one: '1 already active',
    );
    return '$_temp0';
  }

  @override
  String missingCartela(int cartelaNo) {
    return 'missing #$cartelaNo';
  }

  @override
  String removedCartela(int cartelaNo) {
    return 'Removed Cartela #$cartelaNo';
  }

  @override
  String get noCardsToDelete => 'No cards to delete';

  @override
  String get allCardsDeleted => 'All cards deleted';

  @override
  String get newRoundReset => 'New round — marks reset';

  @override
  String bingoAnnounce(int cartelaNo, String kind) {
    return 'BINGO! Cartela #$cartelaNo ($kind)';
  }

  @override
  String bingoMulti(int count, String numbers) {
    return 'BINGO on $count cartelas: $numbers';
  }

  @override
  String errorParsingCard(int cartelaNo) {
    return 'Error parsing card $cartelaNo';
  }

  @override
  String get unlockedQr => 'Unlocked! QR feature enabled.';

  @override
  String get addCardsFirst => 'Add bingo cards first';

  @override
  String get addCardTitle => 'Add Bingo Card(s)';

  @override
  String get addCardHint => 'e.g. 12 or 40-68';

  @override
  String get addCardLabel => 'Cartela number(s)';

  @override
  String get addCardError => 'Enter valid cartela numbers or ranges (1–20000)';

  @override
  String get addCardHelp =>
      'Enter one cartela or range per field. Any cartela from 1 to 20000.';

  @override
  String cartelaRowLabel(int index) {
    return 'Cartela $index';
  }

  @override
  String cartelaSummary(int count, int numbers) {
    return 'Cartelas: $count · Numbers: $numbers';
  }

  @override
  String get removeCartelaRow => 'Remove this cartela row';

  @override
  String get deleteCardTitle => 'Delete Card?';

  @override
  String deleteCardBody(int cartelaNo) {
    return 'Cartela No. $cartelaNo will be removed from this game.';
  }

  @override
  String get deleteAllTitle => 'Delete All Cards?';

  @override
  String get deleteAllBody => 'This will permanently remove every bingo card.';

  @override
  String get newRoundTitle => 'Start New Round?';

  @override
  String get newRoundBody =>
      'This clears all marked numbers and resets the caller history while keeping your cartelas.';

  @override
  String get resetGameTitle => 'Reset Game?';

  @override
  String get resetGameBody =>
      'This clears all marked numbers and starts a fresh game with the same cartelas.';

  @override
  String get resetGameAction => 'Reset Game';

  @override
  String get resetGameDone => 'Game reset — marks cleared';

  @override
  String get enterPassword => 'Enter Password';

  @override
  String get password => 'Password';

  @override
  String get incorrectPassword => 'Incorrect password';

  @override
  String qrTitle(int cartelaNo) {
    return 'Card Numbers QR ($cartelaNo)';
  }

  @override
  String cartelaNoLabel(int cartelaNo) {
    return 'Cartela No. $cartelaNo';
  }

  @override
  String get qrHelp =>
      'Scanning decodes the asset-layout JSON of this card (id, cartela_no, bingo_numbers).';

  @override
  String cartelaHeader(String cartelaNo) {
    return 'Cartela #$cartelaNo';
  }

  @override
  String get freeCell => 'FREE';

  @override
  String get bingo => 'BINGO';

  @override
  String removeCartelaTooltip(int cartelaNo) {
    return 'Remove cartela $cartelaNo';
  }

  @override
  String cellSemanticsFree(int cartelaNo) {
    return 'Cartela $cartelaNo, Free space';
  }

  @override
  String cellSemantics(
    int cartelaNo,
    String letter,
    String number,
    String state,
  ) {
    return 'Cartela $cartelaNo, $letter $number, $state';
  }

  @override
  String get marked => 'marked';

  @override
  String get unmarked => 'unmarked';

  @override
  String get gameModeHorizontalAny => 'Horizontal - Any';

  @override
  String get gameModeHorizontalTouchingFree => 'Horizontal - Touching Free';

  @override
  String get gameModeHorizontalNotTouchingFree =>
      'Horizontal - Not Touching Free';

  @override
  String get gameModeVerticalAny => 'Vertical - Any';

  @override
  String get gameModeVerticalTouchingFree => 'Vertical - Touching Free';

  @override
  String get gameModeVerticalNotTouchingFree => 'Vertical - Not Touching Free';

  @override
  String get gameModeSquaresAny => 'Squares - Any';

  @override
  String get gameModeSquaresTouchingFree => 'Squares - Touching Free';

  @override
  String get gameModeSquaresNotTouchingFree => 'Squares - Not Touching Free';

  @override
  String get gameModeRectanglesAny => 'Rectangles - Any';

  @override
  String get gameModeRectanglesTouchingFree => 'Rectangles - Touching Free';

  @override
  String get gameModeRectanglesNotTouchingFree =>
      'Rectangles - Not Touching Free';

  @override
  String get gameModeDiagonal => 'Diagonal';

  @override
  String get gameModeFourCorners => 'Four Corners';

  @override
  String get gameModeAllLines => 'All Lines';

  @override
  String get gameModeFullHouse => 'Full House';

  @override
  String get gameModeHalfHouse => 'Half House';

  @override
  String get gameModeThreeHorizontalLines => 'Three Horizontal Lines';

  @override
  String get gameModeThreeVerticalLines => 'Three Vertical Lines';

  @override
  String get gameModeThreeByFourRectangle => '3×4 Rectangle';

  @override
  String get gameModeThreeByThreeSquareBorder => '3×3 Square Border';

  @override
  String get gameModeThreeByThreeSquareAndThreeCorners =>
      '3×3 Square + Three Corners';

  @override
  String get gameModeFourSquares => 'Four Squares';

  @override
  String get gameModeTwoSquares => 'Two Squares';

  @override
  String get gameModeThreeSquares => 'Three Squares';

  @override
  String get gameModeDiagonalFromCenter => 'Diagonal from Center';

  @override
  String get gameModeBigIsoscelesTriangle => 'Big Isosceles Triangle';

  @override
  String get gameModeBigRightAngleTriangle => 'Big Right-Angle Triangle';

  @override
  String get gameModeBigFilledYShape => 'Big Filled Y Shape';

  @override
  String get gameModeTwoRightAngleTriangles => 'Two Right-Angle Triangles';

  @override
  String get gameModeTwoTrianglesAndOneCorner => 'Two Triangles + One Corner';

  @override
  String get gameModeOneTriangleAndTwoSquares => 'One Triangle + Two Squares';

  @override
  String get gameModeFourByFourRightAngleTriangle => '4×4 Right-Angle Triangle';

  @override
  String get gameModeFourByFourTriangleAndSquare => '4×4 Triangle + Square';

  @override
  String get gameModeBigPlus => 'Big Plus';

  @override
  String get gameModeBigX => 'Big X';

  @override
  String get gameModeTwoXsOverlapping => 'Two Overlapping Xs';

  @override
  String get gameModeTwoPlusNoOverlap => 'Two Pluses, No Overlap';

  @override
  String get gameModeTwoPlusAndTwoCorners => 'Two Pluses + Two Corners';

  @override
  String get gameModeBigT => 'Big T';

  @override
  String get gameModeTwoTsNoOverlap => 'Two Ts, No Overlap';

  @override
  String get gameModeBigH => 'Big H';

  @override
  String get gameModeBigLHuggingL => 'Big L Hugging L';

  @override
  String get gameModeTwoSmallHsNoOverlap => 'Two Small Hs, No Overlap';

  @override
  String get gameModeBigYShape => 'Big Y Shape';

  @override
  String get gameModeFilledYAndOneCorner => 'Filled Y + One Corner';

  @override
  String get gameModeBigL => 'Big L';

  @override
  String get gameModeBigIsoscelesAndSmallPlus => 'Big Isosceles + Small Plus';

  @override
  String get gameModeBigIsoscelesAndSmallT => 'Big Isosceles + Small T';

  @override
  String get gameModeBigIsoscelesAndSquare => 'Big Isosceles + Square';

  @override
  String get gameModeBigIsoscelesAndLine => 'Big Isosceles + Line';

  @override
  String get gameModeIsoTriangleAndTwoCorners =>
      'Isosceles Triangle + Two Corners';

  @override
  String get gameModeIsoTriangleAndThreeCorners =>
      'Isosceles Triangle + Three Corners';

  @override
  String get gameModeOneHAndOneSquare => 'One H + One Square';

  @override
  String get gameModeOneHAndTwoSquares => 'One H + Two Squares';

  @override
  String get gameModeOneTAndTwoSquares => 'One T + Two Squares';

  @override
  String get gameModeTwoSquaresAndOnePlus => 'Two Squares + One Plus';

  @override
  String get gameModeRectangleAnd3x3Triangle => 'Rectangle + 3×3 Triangle';

  @override
  String get gameModePlusAnd3x3Triangle => 'Plus + 3×3 Triangle';

  @override
  String get gameModeLineAnd3x3Square => 'Line + 3×3 Square';

  @override
  String get gameModeHAndPlus => 'H + Plus';

  @override
  String get gameModeHAndT => 'H + T';

  @override
  String get gameModeHAnd3x3Triangle => 'H + 3×3 Triangle';

  @override
  String get gameModeOneHAndOneRectangle => 'One H + One Rectangle';

  @override
  String get gameModeTwoRectangles => 'Two Rectangles';

  @override
  String get gameModeRectangleAndH => 'Rectangle + H';

  @override
  String get gameModeTwoRectanglesAndTwoCorners =>
      'Two Rectangles + Two Corners';

  @override
  String get gameModeTwoRectanglesAndOneCorner => 'Two Rectangles + One Corner';

  @override
  String get gameModeOneHAndOneLine => 'One H + One Line';

  @override
  String get gameModeHorizontalAnyDesc => 'Any complete 5-cell row';

  @override
  String get gameModeHorizontalTouchingFreeDesc =>
      'Middle row through the FREE centre';

  @override
  String get gameModeHorizontalNotTouchingFreeDesc =>
      'Any row except the middle row';

  @override
  String get gameModeVerticalAnyDesc => 'Any complete 5-cell column';

  @override
  String get gameModeVerticalTouchingFreeDesc =>
      'N column through the FREE centre';

  @override
  String get gameModeVerticalNotTouchingFreeDesc =>
      'Any column except the N column';

  @override
  String get gameModeSquaresAnyDesc => 'Any 2×2 block of 4 cells';

  @override
  String get gameModeSquaresTouchingFreeDesc =>
      '2×2 block including the FREE centre';

  @override
  String get gameModeSquaresNotTouchingFreeDesc =>
      '2×2 block without the FREE centre';

  @override
  String get gameModeRectanglesAnyDesc => 'Any 3×2 or 2×3 block of 6 cells';

  @override
  String get gameModeRectanglesTouchingFreeDesc =>
      '3×2 or 2×3 block including FREE';

  @override
  String get gameModeRectanglesNotTouchingFreeDesc =>
      '3×2 or 2×3 block without FREE';

  @override
  String get gameModeDiagonalDesc => 'Either corner-to-corner diagonal';

  @override
  String get gameModeFourCornersDesc => 'All 4 outer corner cells';

  @override
  String get gameModeAllLinesDesc => 'Every row and column marked';

  @override
  String get gameModeFullHouseDesc => 'All 25 cells on the cartela marked';

  @override
  String get gameModeHalfHouseDesc =>
      '24 of 25 cells marked (one cell short of Full House)';

  @override
  String get gameModeThreeHorizontalLinesDesc =>
      'At least three complete horizontal rows';

  @override
  String get gameModeThreeVerticalLinesDesc =>
      'At least three complete vertical columns';

  @override
  String get gameModeThreeByFourRectangleDesc =>
      'Any 3×4 or 4×3 block of 12 cells';

  @override
  String get gameModeThreeByThreeSquareBorderDesc =>
      'Any complete 3×3 block of 9 cells';

  @override
  String get gameModeThreeByThreeSquareAndThreeCornersDesc =>
      'A complete 3×3 block plus three marked corners outside it';

  @override
  String get gameModeFourSquaresDesc =>
      'Four pairwise non-overlapping 2×2 squares';

  @override
  String get gameModeTwoSquaresDesc =>
      'Two pairwise non-overlapping 2×2 squares';

  @override
  String get gameModeThreeSquaresDesc =>
      'Three pairwise non-overlapping 2×2 squares';

  @override
  String get gameModeDiagonalFromCenterDesc =>
      'Any of the 4 diagonal-from-center 13-cell shapes';

  @override
  String get gameModeBigIsoscelesTriangleDesc =>
      'Any of the 12 large isosceles triangles';

  @override
  String get gameModeBigRightAngleTriangleDesc =>
      'Any of the 4 large right-angle triangles';

  @override
  String get gameModeBigFilledYShapeDesc => 'Any of the 4 filled Y shapes';

  @override
  String get gameModeTwoRightAngleTrianglesDesc =>
      'Two non-overlapping small right-angle triangles';

  @override
  String get gameModeTwoTrianglesAndOneCornerDesc =>
      'Two non-overlapping small right-angle triangles plus a marked corner outside them';

  @override
  String get gameModeOneTriangleAndTwoSquaresDesc =>
      'A small right-angle triangle plus two non-overlapping 2×2 squares';

  @override
  String get gameModeFourByFourRightAngleTriangleDesc =>
      'Any of the 16 right-angle triangles in a 4×4 region';

  @override
  String get gameModeFourByFourTriangleAndSquareDesc =>
      'A 4×4 right-angle triangle plus a disjoint 2×2 square';

  @override
  String get gameModeBigPlusDesc =>
      '8-cell big plus (the FREE centre is not required)';

  @override
  String get gameModeBigXDesc =>
      '8-cell big X (the FREE centre is not required)';

  @override
  String get gameModeTwoXsOverlappingDesc =>
      'Two non-overlapping 5-cell X shapes';

  @override
  String get gameModeTwoPlusNoOverlapDesc =>
      'Two non-overlapping 5-cell plus shapes';

  @override
  String get gameModeTwoPlusAndTwoCornersDesc =>
      'Two non-overlapping plus shapes plus two marked corners outside them';

  @override
  String get gameModeBigTDesc => 'Any of the 4 large T shapes (9 cells each)';

  @override
  String get gameModeTwoTsNoOverlapDesc =>
      'Two non-overlapping 5-cell T shapes';

  @override
  String get gameModeBigHDesc =>
      '12-cell big H (middle bar excludes the FREE centre)';

  @override
  String get gameModeBigLHuggingLDesc =>
      'Any of the 4 large L-hugging-L shapes';

  @override
  String get gameModeTwoSmallHsNoOverlapDesc =>
      'Two non-overlapping small H shapes (7 cells each)';

  @override
  String get gameModeBigYShapeDesc =>
      'Any of the 4 large Y shapes (7 cells each)';

  @override
  String get gameModeFilledYAndOneCornerDesc =>
      'A filled Y shape plus a marked corner outside it';

  @override
  String get gameModeBigLDesc => 'Any of the 4 large L shapes (9 cells each)';

  @override
  String get gameModeBigIsoscelesAndSmallPlusDesc =>
      'A big isosceles triangle plus a disjoint small plus';

  @override
  String get gameModeBigIsoscelesAndSmallTDesc =>
      'A big isosceles triangle plus a disjoint small T';

  @override
  String get gameModeBigIsoscelesAndSquareDesc =>
      'A big isosceles triangle plus a disjoint 2×2 square';

  @override
  String get gameModeBigIsoscelesAndLineDesc =>
      'A big isosceles triangle plus a disjoint line';

  @override
  String get gameModeIsoTriangleAndTwoCornersDesc =>
      'A big isosceles triangle plus two marked corners outside it';

  @override
  String get gameModeIsoTriangleAndThreeCornersDesc =>
      'A big isosceles triangle plus three marked corners outside it';

  @override
  String get gameModeOneHAndOneSquareDesc =>
      'A small H shape plus a disjoint 2×2 square';

  @override
  String get gameModeOneHAndTwoSquaresDesc =>
      'A small H shape plus two non-overlapping 2×2 squares';

  @override
  String get gameModeOneTAndTwoSquaresDesc =>
      'A small T shape plus two non-overlapping 2×2 squares';

  @override
  String get gameModeTwoSquaresAndOnePlusDesc =>
      'Two non-overlapping 2×2 squares plus a disjoint small plus';

  @override
  String get gameModeRectangleAnd3x3TriangleDesc =>
      'A small rectangle plus a disjoint small right-angle triangle';

  @override
  String get gameModePlusAnd3x3TriangleDesc =>
      'A small plus plus a disjoint small right-angle triangle';

  @override
  String get gameModeLineAnd3x3SquareDesc =>
      'A complete line plus a disjoint 3×3 block';

  @override
  String get gameModeHAndPlusDesc =>
      'A small H shape plus a disjoint small plus';

  @override
  String get gameModeHAndTDesc => 'A small H shape plus a disjoint small T';

  @override
  String get gameModeHAnd3x3TriangleDesc =>
      'A small H shape plus a disjoint small right-angle triangle';

  @override
  String get gameModeOneHAndOneRectangleDesc =>
      'A small H shape plus a disjoint rectangle';

  @override
  String get gameModeTwoRectanglesDesc =>
      'Two non-overlapping 6-cell rectangles';

  @override
  String get gameModeRectangleAndHDesc =>
      'A small rectangle plus a disjoint small H shape';

  @override
  String get gameModeTwoRectanglesAndTwoCornersDesc =>
      'Two non-overlapping rectangles plus two marked corners outside them';

  @override
  String get gameModeTwoRectanglesAndOneCornerDesc =>
      'Two non-overlapping rectangles plus a marked corner outside them';

  @override
  String get gameModeOneHAndOneLineDesc =>
      'A small H shape plus a disjoint line';
}
