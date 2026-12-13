// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tigrinya (`ti`).
class AppLocalizationsTi extends AppLocalizations {
  AppLocalizationsTi([String locale = 'ti']) : super(locale);

  @override
  String get appTitle => 'ሃረግ ቢንጎ';

  @override
  String get cancel => 'ሰርዝ';

  @override
  String get apply => 'ተግብር';

  @override
  String get delete => 'ሰርዝ';

  @override
  String get add => 'ወስኽ';

  @override
  String get deleteAll => 'ኩሎም ሰርዝ';

  @override
  String get resetMarks => 'ምልክታት ዳግማይ ጀምር';

  @override
  String get unlock => 'ክፈት';

  @override
  String get sortingModeTitle => 'ኣገባብ መስርዕ';

  @override
  String get sortingModeHint =>
      'ብዙሓት ኩነታት ኣዋህሕር፤ ብቅደም ተከተል ምርጫ ይተግበሩ።\nብጸወታ ቀረባ ዝብል ነቲ ዝተመርጸ ኣገባብ ጸወታ ይጥቀም (ጸወታ እንተዘይተመርጸ ብብዙሕ ምልክት ይመርኮስ)።';

  @override
  String sortedBy(String conditions) {
    return 'ብ$conditions ተሰሪዑ';
  }

  @override
  String get sortCartelaNo => 'ቁጽሪ ካርቴላ';

  @override
  String get sortClosestToGame => 'ብጸወታ ቀረባ';

  @override
  String get sortLeastMarked => 'ብውሑድ ምልክት';

  @override
  String get cardNumberFontSizeTitle => 'መጠን ፊደል ቁጽሪ ካርድ';

  @override
  String get decrease => 'ኣንስ';

  @override
  String get increase => 'ወስኽ';

  @override
  String get resetToDefault => 'ናብ ነባሪ መልስ';

  @override
  String pxValue(String value) {
    return '$value px';
  }

  @override
  String get markingColorTitle => 'ሕብሪ ምልክት';

  @override
  String get languageTitle => 'ቋንቋ';

  @override
  String get languageEnglish => 'እንግሊዝኛ';

  @override
  String get languageTigrinya => 'ትግርኛ';

  @override
  String get languageAmharic => 'ኣምሓርኛ';

  @override
  String get tooltipSortingMode => 'ኣገባብ መስርዕ';

  @override
  String get tooltipMoreOptions => 'ተወሳኺ ኣማራጺታት';

  @override
  String get menuAddCards => 'ካርቴላ(ታት) ቢንጎ ወስኽ';

  @override
  String get menuQuickMark => 'ቅልጡፍ ምልክት (1–75)';

  @override
  String get menuResetGame => 'ጸወታ ዳግማይ ጀምር';

  @override
  String get menuQr => 'QR ቁጽሪ ካርድ';

  @override
  String get menuFontSize => 'መጠን ፊደል ቁጽሪ ካርድ';

  @override
  String get menuMarkingColor => 'ሕብሪ ምልክት';

  @override
  String get menuDeleteAll => 'ኩሎም ካርዳት ሰርዝ';

  @override
  String get menuLanguage => 'ቋንቋ';

  @override
  String get menuTheme => 'ገጽታ';

  @override
  String get themeTitle => 'ገጽታ';

  @override
  String get themeSystem => 'ስርዓት';

  @override
  String get themeLight => 'ብሩህ';

  @override
  String get themeDark => 'ጸሊም';

  @override
  String get moreTitle => 'ተወሳኺ ኣማራጺታት';

  @override
  String get sectionGame => 'ጸወታ';

  @override
  String get sectionAppearance => 'ገጽታ';

  @override
  String get sectionDanger => 'ኣደጋ ዞባ';

  @override
  String get longPressRemoveHint => 'ካርቴላ ንምውጋድ ነዊሕ ጠውቕ።';

  @override
  String get sortChipNone => 'ምርዓድ';

  @override
  String sortChipOne(String label) {
    return 'ምርዓድ፡ $label';
  }

  @override
  String sortChipMany(int count) {
    return 'ምርዓድ፡ $count ሕግታት';
  }

  @override
  String get clearSort => 'ምርዓድ ኣጽሪ';

  @override
  String get selectWinPattern => 'ንድፊ ዓወት ምረጽ';

  @override
  String get gameModeSheetTitle => 'ናይ ዓወት ኣብነታት ምረጽ';

  @override
  String get gameModeMultiHint =>
      'ሓደ ወይ ንምንጋር ዝበዝሑ ኣብነታት ምረጽ። ዝኾነ ዝተመርጸ ኣብነት ምስ ተፈጸመ ካርቴላ ትዕወት።';

  @override
  String get noGame => 'ጸወታ የለን';

  @override
  String get noGameDescription => 'ምልላይ ዓወት ኣጥፍእ';

  @override
  String get noGamePattern => 'ንድፊ ጸወታ የለን';

  @override
  String winningCount(int count) {
    return '$count ተዓዋቲ';
  }

  @override
  String nearWinCount(int count) {
    return 'ቀረባ ዓወት፡ $count';
  }

  @override
  String winPatternsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ናይ ዓወት ኣብነታት',
      one: '1 ናይ ዓወት ኣብነት',
    );
    return '$_temp0';
  }

  @override
  String cartelaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ካርቴላታት',
      one: '1 ካርቴላ',
    );
    return '$_temp0';
  }

  @override
  String bingoCount(int count) {
    return '$count BINGO';
  }

  @override
  String get syncedTap => 'ምልክት ኣብ ኩሎም ካርዳት ይሰማማዕ';

  @override
  String get emptyTitle => 'ካርቴላታትካ ምረጽ';

  @override
  String get emptyBody =>
      'ሓደ ወይ ንሓደ ዝበዝሑ ቁጽርታት ካርቴላ (1–20000) ወስኽ። ኣብ ሓደ ካርቴላ ቁጽሪ ምልክት ምስ ተገብረ ኣብ ኩሎም ንጡፋት ካርቴላታትካ ብራስኡ ምልክት ይግበር።';

  @override
  String get addCardsButton => 'ካርቴላ(ታት) ቢንጎ ወስኽ';

  @override
  String get addCardsShort => 'ካርዳት ወስኽ';

  @override
  String get newRoundShort => 'ሓድሽ ዙር';

  @override
  String get markNumberShort => 'ምልክት #';

  @override
  String get done => 'ተወዲኡ';

  @override
  String get quickMarkTitle => 'ቅልጡፍ ምልክት (1–75)';

  @override
  String get quickMarkHint =>
      'ኣብ ኩሎም ዝተመርጹ ካርቴላታት ንምልክት ምግባር ወይ ንምእላይ ዝኾነ ቁጽሪ ተንክፍ።';

  @override
  String letterNumbersTitle(String letter) {
    return '$letter ቁጽርታት';
  }

  @override
  String toGo(int count) {
    return '$count ይተርፍ';
  }

  @override
  String get celebrationTapHint => 'ንምቕጻል ተንክፍ';

  @override
  String addedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ካርቴላታት ተወሲኾም',
      one: '1 ካርቴላ ተወሲኹ',
    );
    return '$_temp0';
  }

  @override
  String alreadyActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ድሮ ንጡፋት እዮም',
      one: '1 ድሮ ንጡፍ እዩ',
    );
    return '$_temp0';
  }

  @override
  String missingCartela(int cartelaNo) {
    return 'ዝጎደለ #$cartelaNo';
  }

  @override
  String removedCartela(int cartelaNo) {
    return 'ካርቴላ #$cartelaNo ተኣልዩ';
  }

  @override
  String get noCardsToDelete => 'ዝስረዙ ካርዳት የለዉን';

  @override
  String get allCardsDeleted => 'ኩሎም ካርዳት ተሰሪዞም';

  @override
  String get newRoundReset => 'ሓድሽ ዙር — ምልክታት ተመሊሶም';

  @override
  String bingoAnnounce(int cartelaNo, String kind) {
    return 'ቢንጎ! ካርቴላ #$cartelaNo ($kind)';
  }

  @override
  String bingoMulti(int count, String numbers) {
    return 'ኣብ $count ካርቴላታት ቢንጎ፡ $numbers';
  }

  @override
  String errorParsingCard(int cartelaNo) {
    return 'ካርድ $cartelaNo ኣብ ምትሕብባር ጌጋ';
  }

  @override
  String get unlockedQr => 'ተኸፊቱ! QR ባህሪ ተኸፊቱ።';

  @override
  String get addCardsFirst => 'መጀመርታ ካርቴላታት ቢንጎ ወስኽ';

  @override
  String get addCardTitle => 'ካርቴላ(ታት) ቢንጎ ወስኽ';

  @override
  String get addCardHint => 'ኣብነት 12 ወይ 40-68';

  @override
  String get addCardLabel => 'ቁጽሪ ካርቴላ(ታት)';

  @override
  String get addCardError => 'ቅኑዕ ቁጽርታት ወይ ገደባት ካርቴላ (1–20000) ኣእቱ';

  @override
  String get addCardHelp =>
      'ኣብ ነፍሲ ወከፍ መስክር ሓደ ካርቴላ ወይ ገደብ ኣእቱ። ዝኾነ ካርቴላ ካብ 1 ክሳብ 20000።';

  @override
  String cartelaRowLabel(int index) {
    return 'ካርቴላ $index';
  }

  @override
  String cartelaSummary(int count, int numbers) {
    return 'ካርቴላታት፡ $count · ቁጽርታት፡ $numbers';
  }

  @override
  String get removeCartelaRow => 'እዚ መስርዕ ካርቴላ ኣወግድ';

  @override
  String get deleteCardTitle => 'ካርድ ይስረዝ?';

  @override
  String deleteCardBody(int cartelaNo) {
    return 'ካርቴላ ቁጽሪ $cartelaNo ካብዚ ጸወታ ይኣልይ።';
  }

  @override
  String get deleteAllTitle => 'ኩሎም ካርዳት ይስረዙ?';

  @override
  String get deleteAllBody => 'እዚ ኩሎም ካርዳት ቢንጎ ንዘለኣለም የወግድ።';

  @override
  String get newRoundTitle => 'ሓድሽ ዙር ይጀምር?';

  @override
  String get newRoundBody =>
      'እዚ ኩሎም ምልክት ዝተገብረሎም ቁጽርታት የጽሪ እሞ ታሪኽ ጻዕዳ ዳግማይ ይጅምር፣ ካርቴላታትካ ግና ይሕዝ።';

  @override
  String get resetGameTitle => 'ጸወታ ዳግማይ ክጅምር?';

  @override
  String get resetGameBody =>
      'እዚ ኩሎም ምልክት ዝተገብረሎም ቁጽርታት የጽሪ እሞ ብተመሳሳሊ ካርቴላታት ሓድሽ ጸወታ ይጅምር።';

  @override
  String get resetGameAction => 'ጸወታ ጀምር';

  @override
  String get resetGameDone => 'ጸወታ ተጀሚሩ — ምልክታት ተወጊዱ';

  @override
  String get enterPassword => 'መሕደሪ ቃል ኣእቱ';

  @override
  String get password => 'መሕደሪ ቃል';

  @override
  String get incorrectPassword => 'ዘይቅኑዕ መሕደሪ ቃል';

  @override
  String qrTitle(int cartelaNo) {
    return 'QR ቁጽሪ ካርድ ($cartelaNo)';
  }

  @override
  String cartelaNoLabel(int cartelaNo) {
    return 'ካርቴላ ቁጽሪ $cartelaNo';
  }

  @override
  String get qrHelp =>
      'ምቕላስ ናይዚ ካርድ ኣሴት-ኣቀራርብ JSON (id, cartela_no, bingo_numbers) ይትርጉም።';

  @override
  String cartelaHeader(String cartelaNo) {
    return 'ካርቴላ #$cartelaNo';
  }

  @override
  String get freeCell => 'ነጻ';

  @override
  String get bingo => 'BINGO';

  @override
  String removeCartelaTooltip(int cartelaNo) {
    return 'ካርቴላ $cartelaNo ኣልዕል';
  }

  @override
  String cellSemanticsFree(int cartelaNo) {
    return 'ካርቴላ $cartelaNo፣ ነጻ ቦታ';
  }

  @override
  String cellSemantics(
    int cartelaNo,
    String letter,
    String number,
    String state,
  ) {
    return 'ካርቴላ $cartelaNo፣ $letter $number፣ $state';
  }

  @override
  String get marked => 'ምልክት ዝተገብረ';

  @override
  String get unmarked => 'ምልክት ዘይተገብረ';

  @override
  String get gameModeHorizontalAny => 'ኣግድም - ዝኾነ';

  @override
  String get gameModeHorizontalTouchingFree => 'ኣግድም - ነጻ ዝትንክፍ';

  @override
  String get gameModeHorizontalNotTouchingFree => 'ኣግድም - ነጻ ዘይትንክፍ';

  @override
  String get gameModeVerticalAny => 'ትኹል - ዝኾነ';

  @override
  String get gameModeVerticalTouchingFree => 'ትኹል - ነጻ ዝትንክፍ';

  @override
  String get gameModeVerticalNotTouchingFree => 'ትኹል - ነጻ ዘይትንክፍ';

  @override
  String get gameModeSquaresAny => 'ካሬታት - ዝኾነ';

  @override
  String get gameModeSquaresTouchingFree => 'ካሬታት - ነጻ ዝትንክፍ';

  @override
  String get gameModeSquaresNotTouchingFree => 'ካሬታት - ነጻ ዘይትንክፍ';

  @override
  String get gameModeRectanglesAny => 'ሪክታንግላት - ዝኾነ';

  @override
  String get gameModeRectanglesTouchingFree => 'ሪክታንግላት - ነጻ ዝትንክፍ';

  @override
  String get gameModeRectanglesNotTouchingFree => 'ሪክታንግላት - ነጻ ዘይትንክፍ';

  @override
  String get gameModeDiagonal => 'ዲያጎናል';

  @override
  String get gameModeFourCorners => 'ኣርባዕተ ኩርናዓት';

  @override
  String get gameModeAllLines => 'ኩሎም መስመራት';

  @override
  String get gameModeFullHouse => 'ምሉእ ቤት';

  @override
  String get gameModeHorizontalAnyDesc => 'ዝኾነ ዝተማህዘ 5 ሕዋስ መስመር';

  @override
  String get gameModeHorizontalTouchingFreeDesc => 'ማእከላይ መስመር ብነጻ ማእከል';

  @override
  String get gameModeHorizontalNotTouchingFreeDesc =>
      'ካብ ማእከላይ መስመር ወጻኢ ዝኾነ መስመር';

  @override
  String get gameModeVerticalAnyDesc => 'ዝኾነ ዝተማህዘ 5 ሕዋስ ኣምድ';

  @override
  String get gameModeVerticalTouchingFreeDesc => 'ኣምድ N ብነጻ ማእከል';

  @override
  String get gameModeVerticalNotTouchingFreeDesc => 'ካብ ኣምድ N ወጻኢ ዝኾነ ኣምድ';

  @override
  String get gameModeSquaresAnyDesc => 'ዝኾነ 2×2 ብሎክ ናይ 4 ሕዋሳት';

  @override
  String get gameModeSquaresTouchingFreeDesc => 'ነጻ ማእከል ዘጠቓለለ 2×2 ብሎክ';

  @override
  String get gameModeSquaresNotTouchingFreeDesc => 'ነጻ ማእከል ዘይጠቓለለ 2×2 ብሎክ';

  @override
  String get gameModeRectanglesAnyDesc => 'ዝኾነ 3×2 ወይ 2×3 ብሎክ ናይ 6 ሕዋሳት';

  @override
  String get gameModeRectanglesTouchingFreeDesc => 'ነጻ ዘጠቓለለ 3×2 ወይ 2×3 ብሎክ';

  @override
  String get gameModeRectanglesNotTouchingFreeDesc =>
      'ነጻ ዘይጠቓለለ 3×2 ወይ 2×3 ብሎክ';

  @override
  String get gameModeDiagonalDesc => 'ካብ ኩርናዕ ናብ ኩርናዕ ዝኸይድ ዝኾነ ዲያጎናል';

  @override
  String get gameModeFourCornersDesc => 'ኩሎም 4 ወጻኢ ኩርናዓት';

  @override
  String get gameModeAllLinesDesc => 'ኩሎም መስመራትን ኣምድታትን ምልክት ዝተገብረሎም';

  @override
  String get gameModeFullHouseDesc => 'ኩሎም 25 ሕዋሳት ኣብ ካርቴላ ምልክት ዝተገብረሎም';
}
