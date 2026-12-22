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
      'ብዙሓት ኩነታት ኣዋህድ፤ ብቅደም ተኸተል ምርጫ ይተግበሩ።\nብፀወታ ቀረባ ዝብል ነቲ ዝተመርፀ ኣገባብ ፀወታ ይጥቀም (ፀወታ እንተዘይተመርፀ ብብዙሕ ምልክት ይድገፍ)።';

  @override
  String sortedBy(String conditions) {
    return 'ብ$conditions ተሰሪዑ';
  }

  @override
  String get sortCartelaNo => 'ቁፅሪ ካርቴላ';

  @override
  String get sortClosestToGame => 'ብፀወታ ቀረባ';

  @override
  String get sortLeastMarked => 'ብውሑድ ምልክት';

  @override
  String get cardNumberFontSizeTitle => 'መጠን ፊደል ቁፅሪ ካርድ';

  @override
  String get decrease => 'ነክይ';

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
  String get tooltipMoreOptions => 'ተወሳኺ ኣማራፂታት';

  @override
  String get menuAddCards => 'ካርቴላ(ታት) ቢንጎ ወስኽ';

  @override
  String get menuQuickMark => 'ቅልጡፍ ምልክት (1–75)';

  @override
  String get menuResetGame => 'ፀወታ ዳግማይ ጀምር';

  @override
  String get menuQr => 'QR ቁፅሪ ካርድ';

  @override
  String get menuFontSize => 'መጠን ፊደል ቁፅሪ ካርድ';

  @override
  String get menuMarkingColor => 'ሕብሪ ምልክት';

  @override
  String get menuDeleteAll => 'ኩሎም ካርዳት ሰርዝ';

  @override
  String get menuLanguage => 'ቋንቋ';

  @override
  String get menuTheme => 'ገፅታ';

  @override
  String get themeTitle => 'ገፅታ';

  @override
  String get themeSystem => 'ስርዓት';

  @override
  String get themeLight => 'ብሩህ';

  @override
  String get themeDark => 'ፀሊም';

  @override
  String get moreTitle => 'ተወሳኺ ኣማራፂታት';

  @override
  String get sectionGame => 'ፀወታ';

  @override
  String get sectionAppearance => 'ገፅታ';

  @override
  String get sectionDanger => 'ዞባ ሓደጋ';

  @override
  String get longPressRemoveHint => 'ካርቴላ ንምውጋድ ነዊሕ ጠውቕ።';

  @override
  String get menuSort => 'ካርቴላታት ስረዕ';

  @override
  String sortRulesCount(int count) {
    return '$count ሕግታት';
  }

  @override
  String get selectWinPattern => 'ንድፊ ዓወት ምረፅ';

  @override
  String get gameModeSheetTitle => 'ንድፊ ዓወት ምረፅ';

  @override
  String get noGame => 'ፀወታ የለን';

  @override
  String get noGameDescription => 'ምልላይ ዓወት ኣጥፍእ';

  @override
  String get noGamePattern => 'ንድፊ ፀወታ የለን';

  @override
  String winningCount(int count) {
    return '$count ተዓዋቲ';
  }

  @override
  String nearWinCount(int count) {
    return 'ቀረባ ዓወት፡ $count';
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
  String get emptyTitle => 'ካርቴላታትካ ምረፅ';

  @override
  String get emptyBody =>
      'ሓደ ወይ ንሓደ ዝበዝሑ ቁፅርታት ካርቴላ (1–20000) ወስኽ። ኣብ ሓደ ካርቴላ ቁፅሪ ምልክት ምስ ተገብረ ኣብ ኩሎም ንጡፋት ካርቴላታትካ ብባዕሉ ምልክት ይግበር።';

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
      'ኣብ ካርቴላታትካ ንምልክት ምግባር ወይ ንምእላይ ቁፅሪ ተንክፍ። ድሕሪ ነፍሲ ወከፍ ምርጫ ፓነል ይዕፀው።';

  @override
  String numberNotOnCartelas(int number) {
    return 'ቁፅሪ $number ኣብ ካርቴላታትካ የለን።';
  }

  @override
  String letterNumbersTitle(String letter) {
    return '$letter ቁፅርታት';
  }

  @override
  String toGo(int count) {
    return '$count ይተርፍ';
  }

  @override
  String get celebrationTapHint => 'ንምቕፃል ተንክፍ';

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
    return 'ካርድ $cartelaNo ኣብ ምንባብ ጌጋ';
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
  String get addCardLabel => 'ቁፅሪ ካርቴላ(ታት)';

  @override
  String get addCardError => 'ቅኑዕ ቁፅርታት ወይ ገደባት ካርቴላ (1–20000) ኣእቱ';

  @override
  String get addCardHelp =>
      'ኣብ ነፍሲ ወከፍ ሳፁን ሓደ ካርቴላ ወይ ገደብ ኣእቱ። ዝኾነ ካርቴላ ካብ 1 ክሳብ 20000።';

  @override
  String cartelaRowLabel(int index) {
    return 'ካርቴላ $index';
  }

  @override
  String cartelaSummary(int count, int numbers) {
    return 'ካርቴላታት፡ $count · ቁፅርታት፡ $numbers';
  }

  @override
  String get removeCartelaRow => 'እዚ መስርዕ ካርቴላ ኣወግድ';

  @override
  String get deleteCardTitle => 'ካርድ ይስረዝ?';

  @override
  String deleteCardBody(int cartelaNo) {
    return 'ካርቴላ ቁፅሪ $cartelaNo ካብዚ ፀወታ ክእለ እዩ።';
  }

  @override
  String get deleteAllTitle => 'ኩሎም ካርዳት ይስረዙ?';

  @override
  String get deleteAllBody => 'እዚ ኩሎም ካርዳት ቢንጎ ንዘለኣለም የወግድ።';

  @override
  String get newRoundTitle => 'ሓድሽ ዙር ይጀመር?';

  @override
  String get newRoundBody =>
      'እዚ ኩሎም ምልክት ዝተገብረሎም ቁፅርታት የፅሪ እሞ ታሪኽ ፃውዒት ዳግማይ ይጅምር፣ ካርቴላታትካ ግና ይሕዝ።';

  @override
  String get resetGameTitle => 'ፀወታ ዳግማይ ይጀመር?';

  @override
  String get resetGameBody =>
      'እዚ ኩሎም ምልክት ዝተገብረሎም ቁፅርታት የፅሪ እሞ ብተመሳሳሊ ካርቴላታት ሓድሽ ፀወታ ይጅምር።';

  @override
  String get resetGameAction => 'ፀወታ ዳግማይ ጀምር';

  @override
  String get resetGameDone => 'ፀወታ ዳግማይ ተጀሚሩ — ምልክታት ተደምሲሶም';

  @override
  String get enterPassword => 'መሕለፊ ቃል ኣእቱ';

  @override
  String get password => 'መሕለፊ ቃል';

  @override
  String get incorrectPassword => 'ዘይቅኑዕ መሕለፊ ቃል';

  @override
  String qrTitle(int cartelaNo) {
    return 'QR ቁፅሪ ካርድ ($cartelaNo)';
  }

  @override
  String cartelaNoLabel(int cartelaNo) {
    return 'ካርቴላ ቁፅሪ $cartelaNo';
  }

  @override
  String get qrHelp =>
      'ስካን ምግባር ናይዚ ካርድ ኣቀማምጣ JSON (id, cartela_no, bingo_numbers) ይፈትሕ።';

  @override
  String cartelaHeader(String cartelaNo) {
    return 'ካርቴላ #$cartelaNo';
  }

  @override
  String get freeCell => 'ነፃ';

  @override
  String get bingo => 'BINGO';

  @override
  String removeCartelaTooltip(int cartelaNo) {
    return 'ካርቴላ $cartelaNo ኣልዕል';
  }

  @override
  String cellSemanticsFree(int cartelaNo) {
    return 'ካርቴላ $cartelaNo፣ ነፃ ቦታ';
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
  String get gameModeHorizontalAny => 'ጋድም - ዝኾነ';

  @override
  String get gameModeHorizontalTouchingFree => 'ጋድም - ነፃ ዝትንክፍ';

  @override
  String get gameModeHorizontalNotTouchingFree => 'ጋድም - ነፃ ዘይትንክፍ';

  @override
  String get gameModeVerticalAny => 'ትኹል - ዝኾነ';

  @override
  String get gameModeVerticalTouchingFree => 'ትኹል - ነፃ ዝትንክፍ';

  @override
  String get gameModeVerticalNotTouchingFree => 'ትኹል - ነፃ ዘይትንክፍ';

  @override
  String get gameModeSquaresAny => 'ካሬታት - ዝኾነ';

  @override
  String get gameModeSquaresTouchingFree => 'ካሬታት - ነፃ ዝትንክፍ';

  @override
  String get gameModeSquaresNotTouchingFree => 'ካሬታት - ነፃ ዘይትንክፍ';

  @override
  String get gameModeRectanglesAny => 'ሪክታንግላት - ዝኾነ';

  @override
  String get gameModeRectanglesTouchingFree => 'ሪክታንግላት - ነፃ ዝትንክፍ';

  @override
  String get gameModeRectanglesNotTouchingFree => 'ሪክታንግላት - ነፃ ዘይትንክፍ';

  @override
  String get gameModeDiagonal => 'ዲያጎናል';

  @override
  String get gameModeFourCorners => 'ኣርባዕተ ኩርናዓት';

  @override
  String get gameModeAllLines => 'ኩሎም መስመራት';

  @override
  String get gameModeFullHouse => 'ምሉእ ካርቴላ';

  @override
  String get gameModeHalfHouse => 'ግማሽ ቤት';

  @override
  String get gameModeThreeHorizontalLines => '3 አግድም መስመር';

  @override
  String get gameModeThreeVerticalLines => '3 ቁም መስመር';

  @override
  String get gameModeThreeByFourRectangle => '3ብ4 ርቡዕ ኩርናዕ';

  @override
  String get gameModeThreeByThreeSquareBorder => '3ብ3 ትርብዒት';

  @override
  String get gameModeThreeByThreeSquareAndThreeCorners => '3ብ3 ስኴር + 3 ኣንጎሎ';

  @override
  String get gameModeFourSquares => '4 ስኴር';

  @override
  String get gameModeTwoSquares => '2 ስኴር';

  @override
  String get gameModeThreeSquares => '3 ስኴር';

  @override
  String get gameModeDiagonalFromCenter => '3 መስመራት ካብ ሓደ ኣንጎሎ';

  @override
  String get gameModeBigIsoscelesTriangle => 'ሸዲድ ኣይሶስለስ ኩርናዕ';

  @override
  String get gameModeBigRightAngleTriangle => 'ዓባዪ ስሉስ ኩርናዕ';

  @override
  String get gameModeBigFilledYShape => 'ሸዲድ ኣይሶስለስ Y';

  @override
  String get gameModeTwoRightAngleTriangles => '2 ኣናእሽተይ ስሉስ ኩርናዕ';

  @override
  String get gameModeTwoTrianglesAndOneCorner => '2 ስሉስ ኩርናዕ + 1 ኣንጎሎ';

  @override
  String get gameModeOneTriangleAndTwoSquares => '1 ስሉስ ኩርናዕ + 2 ስኴር';

  @override
  String get gameModeFourByFourRightAngleTriangle => '4ብ4 ስሉስ ኩርናዕ';

  @override
  String get gameModeFourByFourTriangleAndSquare => '4ብ4 ስሉስ ኩርናዕ + ስኴር';

  @override
  String get gameModeBigPlus => 'ዓባዪ መስቀል';

  @override
  String get gameModeBigX => 'ዓባዪ ኤክስ';

  @override
  String get gameModeTwoXsOverlapping => '2 ኣናእሽተይ ኤክስ';

  @override
  String get gameModeTwoPlusNoOverlap => '2 ኣናእሽተይ መስቀል';

  @override
  String get gameModeTwoPlusAndTwoCorners => '2 መስቀል + 2 ኣንጎሎ';

  @override
  String get gameModeBigT => 'ዓባዪ ቲ';

  @override
  String get gameModeTwoTsNoOverlap => '2 ኣናእሽተይ ቲ';

  @override
  String get gameModeBigH => 'ዓብዪ ኤች';

  @override
  String get gameModeBigLHuggingL => 'ድርብ ፊደል ገ';

  @override
  String get gameModeTwoSmallHsNoOverlap => '2 ኣናእሽተይ ኤች';

  @override
  String get gameModeBigYShape => 'Y ቅርፅ';

  @override
  String get gameModeFilledYAndOneCorner => 'ሸዲድ ኣይሶስለስ Y + 1 ኣንጎሎ';

  @override
  String get gameModeBigL => 'ነፀላ ፊደል ገ';

  @override
  String get gameModeBigIsoscelesAndSmallPlus => 'ሸዲድ ኣይሶስለስ ምስ መስቀል';

  @override
  String get gameModeBigIsoscelesAndSmallT => 'ሸዲድ ኣይሶስለስ ምስ ቲ';

  @override
  String get gameModeBigIsoscelesAndSquare => 'ሸዲድ ኣይሶስለስ ስኴር';

  @override
  String get gameModeBigIsoscelesAndLine => 'ሸዲድ ኣይሶስለስ መስመር';

  @override
  String get gameModeIsoTriangleAndTwoCorners => 'ኣይሶስለስ + 2 ኣንጎሎ';

  @override
  String get gameModeIsoTriangleAndThreeCorners => 'ኣይሶስለስ + 3 ኣንጎሎ';

  @override
  String get gameModeOneHAndOneSquare => 'ስኴር ኤች';

  @override
  String get gameModeOneHAndTwoSquares => '1 ኤች + 2 ስኴር';

  @override
  String get gameModeOneTAndTwoSquares => '1 T + 2 ስኴር';

  @override
  String get gameModeTwoSquaresAndOnePlus => '2 ስኴር + 1 መስቀል';

  @override
  String get gameModeRectangleAnd3x3Triangle => 'ርቡዕ + 3ብ3 ስሉስ ኩርናዕ';

  @override
  String get gameModePlusAnd3x3Triangle => 'መስቀል + 3ብ3 ስሉስ ኩርናዕ';

  @override
  String get gameModeLineAnd3x3Square => '1 መስመር + 3ብ3 ስኴር';

  @override
  String get gameModeHAndPlus => 'ኤች + መስቀል';

  @override
  String get gameModeHAndT => 'ኤች + T';

  @override
  String get gameModeHAnd3x3Triangle => 'ኤች + 3ብ3 ስሉስ ኩርናዕ';

  @override
  String get gameModeOneHAndOneRectangle => 'ርቡዕ ኩርናዕ ኤች';

  @override
  String get gameModeTwoRectangles => '2 ርቡዕ ኩርናዕ';

  @override
  String get gameModeRectangleAndH => 'ርቡዕ + ኤች';

  @override
  String get gameModeTwoRectanglesAndTwoCorners => '2 ርቡዕ + 2 ኣንጎሎ';

  @override
  String get gameModeTwoRectanglesAndOneCorner => '2 ርቡዕ + 1 ኣንጎሎ';

  @override
  String get gameModeOneHAndOneLine => '1 ኤች + 1 መስመር';

  @override
  String get gameModeHorizontalAnyDesc => 'ዝኾነ ምሉእ 5 ሳፁን መስመር';

  @override
  String get gameModeHorizontalTouchingFreeDesc => 'ብነፃ ማእከል ዝሓልፍ ማእከላይ መስመር';

  @override
  String get gameModeHorizontalNotTouchingFreeDesc =>
      'ካብ ማእከላይ መስመር ወፃኢ ዝኾነ መስመር';

  @override
  String get gameModeVerticalAnyDesc => 'ዝኾነ ምሉእ 5 ሳፁን ኣምድ';

  @override
  String get gameModeVerticalTouchingFreeDesc => 'ብነፃ ማእከል ዝሓልፍ ኣምድ N';

  @override
  String get gameModeVerticalNotTouchingFreeDesc => 'ካብ ኣምድ N ወፃኢ ዝኾነ ኣምድ';

  @override
  String get gameModeSquaresAnyDesc => 'ዝኾነ 2×2 ብሎክ ናይ 4 ሳፁናት';

  @override
  String get gameModeSquaresTouchingFreeDesc => 'ነፃ ማእከል ዘጠቓለለ 2×2 ብሎክ';

  @override
  String get gameModeSquaresNotTouchingFreeDesc => 'ነፃ ማእከል ዘይጠቓለለ 2×2 ብሎክ';

  @override
  String get gameModeRectanglesAnyDesc => 'ዝኾነ 3×2 ወይ 2×3 ብሎክ ናይ 6 ሳፁናት';

  @override
  String get gameModeRectanglesTouchingFreeDesc => 'ነፃ ዘጠቓለለ 3×2 ወይ 2×3 ብሎክ';

  @override
  String get gameModeRectanglesNotTouchingFreeDesc =>
      'ነፃ ዘይጠቓለለ 3×2 ወይ 2×3 ብሎክ';

  @override
  String get gameModeDiagonalDesc => 'ካብ ኩርናዕ ናብ ኩርናዕ ዝኸይድ ዝኾነ ዲያጎናል';

  @override
  String get gameModeFourCornersDesc => 'ኩሎም 4 ናይ ደገ ኩርናዓት ሳፁናት';

  @override
  String get gameModeAllLinesDesc => 'ኩሎም መስመራትን ኣምድታትን ምልክት ዝተገብረሎም';

  @override
  String get gameModeFullHouseDesc => 'ኩሎም 25 ሳፁናት ኣብ ካርቴላ ምልክት ዝተገብረሎም';

  @override
  String get gameModeHalfHouseDesc =>
      '24 ካብ 25 ሳፁናት ተገብሩ (ንግ ሳፅን ግማሽ ወርሒ Full House)';

  @override
  String get gameModeThreeHorizontalLinesDesc => 'ቢያንስ 3 ምሉእ አግድም መስመር';

  @override
  String get gameModeThreeVerticalLinesDesc => 'ቢያንስ 3 ምሉእ ቁም መስመር';

  @override
  String get gameModeThreeByFourRectangleDesc =>
      'ዝኾነ 3×4 ወይ 4×3 ብሎክ ናይ 12 ሳፁናት';

  @override
  String get gameModeThreeByThreeSquareBorderDesc => 'ምሉእ 3×3 ብሎክ (9 ሳፁናት)';

  @override
  String get gameModeThreeByThreeSquareAndThreeCornersDesc =>
      'ምሉእ 3×3 ስኴር + 3 ምልክት ዝተገብረሎም ኣንጎሎ ወፃኢ';

  @override
  String get gameModeFourSquaresDesc => '4 ኣብ መንጎኦም ዘይተራኽቡ 2×2 ስኴር';

  @override
  String get gameModeTwoSquaresDesc => '2 ኣብ መንጎኦም ዘይተራኽቡ 2×2 ስኴር';

  @override
  String get gameModeThreeSquaresDesc => '3 ኣብ መንጎኦም ዘይተራኽቡ 2×2 ስኴር';

  @override
  String get gameModeDiagonalFromCenterDesc =>
      'ካብ 4 ካብ-ማእከል ዲያጎናል ዝቖሙ 13 ሳፁን ቅርፂ';

  @override
  String get gameModeBigIsoscelesTriangleDesc => 'ካብ 12 ዓበይቲ ሸዲድ ኣይሶስለስ ኩርናዕ';

  @override
  String get gameModeBigRightAngleTriangleDesc => 'ካብ 4 ዓበይቲ ዓባዪ ስሉስ ኩርናዕ';

  @override
  String get gameModeBigFilledYShapeDesc => 'ካብ 4 ሸዲድ ኣይሶስለስ Y ቅርፂ';

  @override
  String get gameModeTwoRightAngleTrianglesDesc => '2 ዘይተራኽቡ ንእሽቶ ስሉስ ኩርናዕ';

  @override
  String get gameModeTwoTrianglesAndOneCornerDesc =>
      '2 ዘይተራኽቡ ንእሽቶ ስሉስ ኩርናዕ + ምልክት ዝተገብረሉ ኣንጎሎ ወፃኢ';

  @override
  String get gameModeOneTriangleAndTwoSquaresDesc =>
      'ሓደ ንእሽቶ ስሉስ ኩርናዕ + 2 ዘይተራኽቡ 2×2 ስኴር';

  @override
  String get gameModeFourByFourRightAngleTriangleDesc =>
      'ካብ 16 ኣብ 4×4 ዞባ ዝርከቡ ስሉስ ኩርናዕ';

  @override
  String get gameModeFourByFourTriangleAndSquareDesc =>
      '4×4 ስሉስ ኩርናዕ + ዘይተራኽበ 2×2 ስኴር';

  @override
  String get gameModeBigPlusDesc => 'ካብ 8 ሳፁናት ዝቖመ ዓቢ መስቀል (ነፃ ማእከል ኣይሓትትን)';

  @override
  String get gameModeBigXDesc => 'ካብ 8 ሳፁናት ዝቖመ ዓቢ ኤክስ (ነፃ ማእከል ኣይሓትትን)';

  @override
  String get gameModeTwoXsOverlappingDesc => '2 ዘይተራኽቡ ናይ 5 ሳፁን ኤክስ ቅርፂ';

  @override
  String get gameModeTwoPlusNoOverlapDesc => '2 ዘይተራኽቡ ናይ 5 ሳፁን መስቀል';

  @override
  String get gameModeTwoPlusAndTwoCornersDesc =>
      '2 ዘይተራኽቡ መስቀል + 2 ምልክት ዝተገብረሎም ኣንጎሎ ወፃኢ';

  @override
  String get gameModeBigTDesc => 'ካብ 4 ዓበይቲ ቲ ቅርፂ (9 ሳፁናት ነፍሲ ወከፍ)';

  @override
  String get gameModeTwoTsNoOverlapDesc => '2 ዘይተራኽቡ ናይ 5 ሳፁን ቲ ቅርፂ';

  @override
  String get gameModeBigHDesc =>
      'ካብ 12 ሳፁናት ዝቖመ ዓቢ ኤች (ማእከላይ መስመር ነፃ ማእከል ኣይጠቓለልን)';

  @override
  String get gameModeBigLHuggingLDesc => 'ካብ 4 ዓበይቲ ድርብ ፊደል ገ ቅርፂ';

  @override
  String get gameModeTwoSmallHsNoOverlapDesc =>
      '2 ዘይተራኽቡ ንእሽቶ ኤች ቅርፂ (7 ሳፁናት ነፍሲ ወከፍ)';

  @override
  String get gameModeBigYShapeDesc => 'ካብ 4 ዓበይቲ Y ቅርፂ (7 ሳፁናት ነፍሲ ወከፍ)';

  @override
  String get gameModeFilledYAndOneCornerDesc =>
      'ሸዲድ ኣይሶስለስ Y + ምልክት ዝተገብረሉ ኣንጎሎ ወፃኢ';

  @override
  String get gameModeBigLDesc => 'ካብ 4 ዓበይቲ ነፀላ ፊደል ገ ቅርፂ (9 ሳፁናት ነፍሲ ወከፍ)';

  @override
  String get gameModeBigIsoscelesAndSmallPlusDesc =>
      'ዓቢ ኣይሶስለስ ኩርናዕ + ዘይተራኽበ ንእሽቶ መስቀል';

  @override
  String get gameModeBigIsoscelesAndSmallTDesc =>
      'ዓቢ ኣይሶስለስ ኩርናዕ + ዘይተራኽበ ንእሽቶ ቲ';

  @override
  String get gameModeBigIsoscelesAndSquareDesc =>
      'ዓቢ ኣይሶስለስ ኩርናዕ + ዘይተራኽበ 2×2 ስኴር';

  @override
  String get gameModeBigIsoscelesAndLineDesc => 'ዓቢ ኣይሶስለስ ኩርናዕ + ዘይተራኽበ መስመር';

  @override
  String get gameModeIsoTriangleAndTwoCornersDesc =>
      'ዓቢ ኣይሶስለስ ኩርናዕ + 2 ምልክት ዝተገብረሎም ኣንጎሎ ወፃኢ';

  @override
  String get gameModeIsoTriangleAndThreeCornersDesc =>
      'ዓቢ ኣይሶስለስ ኩርናዕ + 3 ምልክት ዝተገብረሎም ኣንጎሎ ወፃኢ';

  @override
  String get gameModeOneHAndOneSquareDesc => 'ንእሽቶ ኤች + ዘይተራኽበ 2×2 ስኴር';

  @override
  String get gameModeOneHAndTwoSquaresDesc => 'ንእሽቶ ኤች + 2 ዘይተራኽቡ 2×2 ስኴር';

  @override
  String get gameModeOneTAndTwoSquaresDesc => 'ንእሽቶ ቲ + 2 ዘይተራኽቡ 2×2 ስኴር';

  @override
  String get gameModeTwoSquaresAndOnePlusDesc =>
      '2 ዘይተራኽቡ 2×2 ስኴር + ዘይተራኽበ ንእሽቶ መስቀል';

  @override
  String get gameModeRectangleAnd3x3TriangleDesc =>
      'ንእሽቶ ርቡዕ ኩርናዕ + ዘይተራኽበ ንእሽቶ ስሉስ ኩርናዕ';

  @override
  String get gameModePlusAnd3x3TriangleDesc =>
      'ንእሽቶ መስቀል + ዘይተራኽበ ንእሽቶ ስሉስ ኩርናዕ';

  @override
  String get gameModeLineAnd3x3SquareDesc => 'ምሉእ መስመር + ዘይተራኽበ 3×3 ስኴር';

  @override
  String get gameModeHAndPlusDesc => 'ንእሽቶ ኤች + ዘይተራኽበ ንእሽቶ መስቀል';

  @override
  String get gameModeHAndTDesc => 'ንእሽቶ ኤች + ዘይተራኽበ ንእሽቶ ቲ';

  @override
  String get gameModeHAnd3x3TriangleDesc => 'ንእሽቶ ኤች + ዘይተራኽበ ንእሽቶ ስሉስ ኩርናዕ';

  @override
  String get gameModeOneHAndOneRectangleDesc => 'ንእሽቶ ኤች + ዘይተራኽበ ርቡዕ ኩርናዕ';

  @override
  String get gameModeTwoRectanglesDesc => '2 ዘይተራኽቡ ናይ 6 ሳፁን ርቡዕ ኩርናዕ';

  @override
  String get gameModeRectangleAndHDesc => 'ርቡዕ ኩርናዕ + ዘይተራኽበ ንእሽቶ ኤች';

  @override
  String get gameModeTwoRectanglesAndTwoCornersDesc =>
      '2 ዘይተራኽቡ ርቡዕ ኩርናዕ + 2 ምልክት ዝተገብረሎም ኣንጎሎ ወፃኢ';

  @override
  String get gameModeTwoRectanglesAndOneCornerDesc =>
      '2 ዘይተራኽቡ ርቡዕ ኩርናዕ + ምልክት ዝተገብረሉ ኣንጎሎ ወፃኢ';

  @override
  String get gameModeOneHAndOneLineDesc => 'ንእሽቶ ኤች + ዘይተራኽበ መስመር';
}
