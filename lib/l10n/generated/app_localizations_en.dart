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
}
