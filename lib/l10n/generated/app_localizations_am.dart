// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appTitle => 'ሃረግ ቢንጎ';

  @override
  String get cancel => 'ይቅር';

  @override
  String get apply => 'ተግብር';

  @override
  String get delete => 'ሰርዝ';

  @override
  String get add => 'አክል';

  @override
  String get deleteAll => 'ሁሉንም ሰርዝ';

  @override
  String get resetMarks => 'ምልክቶችን አጥፋ';

  @override
  String get unlock => 'ክፈት';

  @override
  String get sortingModeTitle => 'የደረጃ አሰጣጥ ዘዴ';

  @override
  String get sortingModeHint =>
      'ብዙ ሁኔታዎችን አጣምር፤ በምርጫ ቅደም ተከተል ይተገበራሉ።\nበጨዋታ ቅርብ የተመረጠውን የጨዋታ ሁኔታ ይጠቀማል (ጨዋታ ካልተመረጠ ብዙ ምልክት ወዳለው ይመለሳል)።';

  @override
  String sortedBy(String conditions) {
    return 'በ$conditions ተደራጅቷል';
  }

  @override
  String get sortCartelaNo => 'የካርቴላ ቁጥር';

  @override
  String get sortClosestToGame => 'በጨዋታ ቅርብ';

  @override
  String get sortLeastMarked => 'በትንሹ ምልክት';

  @override
  String get cardNumberFontSizeTitle => 'የካርድ ቁጥር የፊደል መጠን';

  @override
  String get decrease => 'ቀንስ';

  @override
  String get increase => 'ጨምር';

  @override
  String get resetToDefault => 'ወደ ነባሪ መልስ';

  @override
  String pxValue(String value) {
    return '$value px';
  }

  @override
  String get markingColorTitle => 'የምልክት ቀለም';

  @override
  String get languageTitle => 'ቋንቋ';

  @override
  String get languageEnglish => 'እንግሊዝኛ';

  @override
  String get languageTigrinya => 'ትግርኛ';

  @override
  String get languageAmharic => 'አማርኛ';

  @override
  String get tooltipSortingMode => 'የደረጃ አሰጣጥ ዘዴ';

  @override
  String get tooltipMoreOptions => 'ተጨማሪ አማራጮች';

  @override
  String get menuAddCards => 'የቢንጎ ካርቴላ(ዎች) አክል';

  @override
  String get menuQuickMark => 'ፈጣን ምልክት (1–75)';

  @override
  String get menuResetGame => 'ጨዋታን ዳግም አስጀምር';

  @override
  String get menuQr => 'የካርድ ቁጥሮች QR';

  @override
  String get menuFontSize => 'የካርድ ቁጥር የፊደል መጠን';

  @override
  String get menuMarkingColor => 'የምልክት ቀለም';

  @override
  String get menuDeleteAll => 'ሁሉንም ካርዶች ሰርዝ';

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
  String get themeDark => 'ጨለማ';

  @override
  String get moreTitle => 'ተጨማሪ አማራጮች';

  @override
  String get sectionGame => 'ጨዋታ';

  @override
  String get sectionAppearance => 'ገጽታ';

  @override
  String get sectionDanger => 'አደገኛ ክፍል';

  @override
  String get longPressRemoveHint => 'ካርቴላን ለማስወገድ ረጅም ጊዜ ይጫኑ።';

  @override
  String get menuSort => 'ካርቴላዎችን ደርድር';

  @override
  String sortRulesCount(int count) {
    return '$count ደንቦች';
  }

  @override
  String get selectWinPattern => 'የአሸናፊነት ንድፍ ምረጥ';

  @override
  String get gameModeSheetTitle => 'የአሸናፊነት ንድፎችን ምረጥ';

  @override
  String get gameModeMultiHint =>
      'አንድ ወይም ከዚያ በላይ ንድፎችን ይምረጡ። ከተመረጡት ንድፎች አንዱ ሲሞላ ካርቴላው ያሸንፋል።';

  @override
  String get noGame => 'ጨዋታ የለም';

  @override
  String get noGameDescription => 'የአሸናፊነት መለያን አጥፋ';

  @override
  String get noGamePattern => 'የጨዋታ ንድፍ የለም';

  @override
  String winningCount(int count) {
    return '$count አሸናፊ';
  }

  @override
  String nearWinCount(int count) {
    return 'ለማሸነፍ የተቃረቡ፡ $count';
  }

  @override
  String winPatternsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count የአሸናፊነት ንድፎች',
      one: '1 የአሸናፊነት ንድፍ',
    );
    return '$_temp0';
  }

  @override
  String cartelaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ካርቴላዎች',
      one: '1 ካርቴላ',
    );
    return '$_temp0';
  }

  @override
  String bingoCount(int count) {
    return '$count BINGO';
  }

  @override
  String get syncedTap => 'ምልክት በሁሉም ካርዶች ላይ ይመሳሰላል';

  @override
  String get emptyTitle => 'ካርቴላዎችዎን ይምረጡ';

  @override
  String get emptyBody =>
      'አንድ ወይም ከዚያ በላይ የካርቴላ ቁጥሮች (1–20000) ያክሉ። በአንድ ካርቴላ ላይ ቁጥር ምልክት ሲደረግ በሁሉም ንቁ ካርቴላዎችዎ ላይ በራስ-ሰር ምልክት ይደረጋል።';

  @override
  String get addCardsButton => 'የቢንጎ ካርቴላ(ዎች) አክል';

  @override
  String get addCardsShort => 'ካርዶች አክል';

  @override
  String get newRoundShort => 'አዲስ ዙር';

  @override
  String get markNumberShort => 'ምልክት #';

  @override
  String get done => 'ጨርስ';

  @override
  String get quickMarkTitle => 'ፈጣን ምልክት (1–75)';

  @override
  String get quickMarkHint =>
      'በካርቴላዎችዎ ላይ ምልክት ለማድረግ ወይም ለማንሳት ቁጥር ይንኩ። ከእያንዳንዱ ምርጫ በኋላ መስኮቱ ይዘጋል።';

  @override
  String numberNotOnCartelas(int number) {
    return 'ቁጥር $number በካርቴላዎችዎ ላይ የለም።';
  }

  @override
  String letterNumbersTitle(String letter) {
    return '$letter ቁጥሮች';
  }

  @override
  String toGo(int count) {
    return '$count ይቀራል';
  }

  @override
  String get celebrationTapHint => 'ለመቀጠል ይንኩ';

  @override
  String addedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ካርቴላዎች ተጨምረዋል',
      one: '1 ካርቴላ ተጨምሯል',
    );
    return '$_temp0';
  }

  @override
  String alreadyActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count አስቀድመው ንቁ ናቸው',
      one: '1 አስቀድሞ ንቁ ነው',
    );
    return '$_temp0';
  }

  @override
  String missingCartela(int cartelaNo) {
    return 'ያልተገኘ #$cartelaNo';
  }

  @override
  String removedCartela(int cartelaNo) {
    return 'ካርቴላ #$cartelaNo ተወግዷል';
  }

  @override
  String get noCardsToDelete => 'የሚሰረዙ ካርዶች የሉም';

  @override
  String get allCardsDeleted => 'ሁሉም ካርዶች ተሰርዘዋል';

  @override
  String get newRoundReset => 'አዲስ ዙር — ምልክቶች ተመልሰዋል';

  @override
  String bingoAnnounce(int cartelaNo, String kind) {
    return 'ቢንጎ! ካርቴላ #$cartelaNo ($kind)';
  }

  @override
  String bingoMulti(int count, String numbers) {
    return 'በ$count ካርቴላዎች ላይ ቢንጎ፡ $numbers';
  }

  @override
  String errorParsingCard(int cartelaNo) {
    return 'ካርድ $cartelaNoን በማንበብ ላይ ስህተት';
  }

  @override
  String get unlockedQr => 'ተከፍቷል! የQR ባህሪ ነቅቷል።';

  @override
  String get addCardsFirst => 'መጀመሪያ የቢንጎ ካርዶችን ያክሉ';

  @override
  String get addCardTitle => 'የቢንጎ ካርቴላ(ዎች) አክል';

  @override
  String get addCardHint => 'ለምሳሌ 12 ወይም 40-68';

  @override
  String get addCardLabel => 'የካርቴላ ቁጥር(ቁጥሮች)';

  @override
  String get addCardError => 'ትክክለኛ የካርቴላ ቁጥሮች ወይም ክልሎች (1–20000) ያስገቡ';

  @override
  String get addCardHelp =>
      'በእያንዳንዱ ሳጥን አንድ ካርቴላ ወይም ክልል ያስገቡ። ከ1 እስከ 20000 ያለ ማንኛውም ካርቴላ።';

  @override
  String cartelaRowLabel(int index) {
    return 'ካርቴላ $index';
  }

  @override
  String cartelaSummary(int count, int numbers) {
    return 'ካርቴላዎች፡ $count · ቁጥሮች፡ $numbers';
  }

  @override
  String get removeCartelaRow => 'ይህን የካርቴላ ረድፍ አስወግድ';

  @override
  String get deleteCardTitle => 'ካርድ ይሰረዝ?';

  @override
  String deleteCardBody(int cartelaNo) {
    return 'ካርቴላ ቁጥር $cartelaNo ከዚህ ጨዋታ ይወገዳል።';
  }

  @override
  String get deleteAllTitle => 'ሁሉም ካርዶች ይሰረዙ?';

  @override
  String get deleteAllBody => 'ይህ ሁሉንም የቢንጎ ካርዶች እስከመጨረሻ ያስወግዳል።';

  @override
  String get newRoundTitle => 'አዲስ ዙር ይጀመር?';

  @override
  String get newRoundBody =>
      'ይህ ሁሉንም ምልክት የተደረገባቸውን ቁጥሮች ያጠፋል እና የጥሪ ታሪክን እንደገና ያስጀምራል፣ ካርቴላዎችዎን ግን ይይዛል።';

  @override
  String get resetGameTitle => 'ጨዋታው ዳግም ይጀመር?';

  @override
  String get resetGameBody =>
      'ይህ ሁሉንም ምልክት የተደረገባቸውን ቁጥሮች ያጠፋል እና በተመሳሳዩ ካርቴላዎች አዲስ ጨዋታ ይጀምራል።';

  @override
  String get resetGameAction => 'ጨዋታ ዳግም አስጀምር';

  @override
  String get resetGameDone => 'ጨዋታው ዳግም ተጀምሯል — ምልክቶች ጸድተዋል';

  @override
  String get enterPassword => 'የይለፍ ቃል ያስገቡ';

  @override
  String get password => 'የይለፍ ቃል';

  @override
  String get incorrectPassword => 'የተሳሳተ የይለፍ ቃል';

  @override
  String qrTitle(int cartelaNo) {
    return 'የካርድ ቁጥሮች QR ($cartelaNo)';
  }

  @override
  String cartelaNoLabel(int cartelaNo) {
    return 'ካርቴላ ቁጥር $cartelaNo';
  }

  @override
  String get qrHelp =>
      'መቃኘት የዚህን ካርድ የአሴት-አቀማመጥ JSON (id, cartela_no, bingo_numbers) ይፈታል።';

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
    return 'ካርቴላ $cartelaNo አስወግድ';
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
  String get marked => 'ምልክት የተደረገ';

  @override
  String get unmarked => 'ምልክት ያልተደረገ';

  @override
  String get gameModeHorizontalAny => 'አግድም - ማንኛውም';

  @override
  String get gameModeHorizontalTouchingFree => 'አግድም - ነጻውን የሚነካ';

  @override
  String get gameModeHorizontalNotTouchingFree => 'አግድም - ነጻውን የማይነካ';

  @override
  String get gameModeVerticalAny => 'አቀባዊ - ማንኛውም';

  @override
  String get gameModeVerticalTouchingFree => 'አቀባዊ - ነጻውን የሚነካ';

  @override
  String get gameModeVerticalNotTouchingFree => 'አቀባዊ - ነጻውን የማይነካ';

  @override
  String get gameModeSquaresAny => 'ካሬዎች - ማንኛውም';

  @override
  String get gameModeSquaresTouchingFree => 'ካሬዎች - ነጻውን የሚነካ';

  @override
  String get gameModeSquaresNotTouchingFree => 'ካሬዎች - ነጻውን የማይነካ';

  @override
  String get gameModeRectanglesAny => 'ሬክታንግሎች - ማንኛውም';

  @override
  String get gameModeRectanglesTouchingFree => 'ሬክታንግሎች - ነጻውን የሚነካ';

  @override
  String get gameModeRectanglesNotTouchingFree => 'ሬክታንግሎች - ነጻውን የማይነካ';

  @override
  String get gameModeDiagonal => 'ዲያጎናል';

  @override
  String get gameModeFourCorners => 'አራቱ ማዕዘኖች';

  @override
  String get gameModeAllLines => 'ሁሉም መስመሮች';

  @override
  String get gameModeFullHouse => 'ሙሉ ካርቴላ';

  @override
  String get gameModeHorizontalAnyDesc => 'ማንኛውም የተሟላ 5 ሳጥን ረድፍ';

  @override
  String get gameModeHorizontalTouchingFreeDesc => 'በነጻው መሃል የሚያልፍ መካከለኛው ረድፍ';

  @override
  String get gameModeHorizontalNotTouchingFreeDesc =>
      'ከመካከለኛው ረድፍ በቀር ማንኛውም ረድፍ';

  @override
  String get gameModeVerticalAnyDesc => 'ማንኛውም የተሟላ 5 ሳጥን አምድ';

  @override
  String get gameModeVerticalTouchingFreeDesc => 'በነጻው መሃል የሚያልፍ የN አምድ';

  @override
  String get gameModeVerticalNotTouchingFreeDesc => 'ከN አምድ በቀር ማንኛውም አምድ';

  @override
  String get gameModeSquaresAnyDesc => 'ማንኛውም 2×2 የ4 ሳጥኖች ብሎክ';

  @override
  String get gameModeSquaresTouchingFreeDesc => 'ነጻውን መሃል የሚያካትት 2×2 ብሎክ';

  @override
  String get gameModeSquaresNotTouchingFreeDesc => 'ነጻውን መሃል የማያካትት 2×2 ብሎክ';

  @override
  String get gameModeRectanglesAnyDesc => 'ማንኛውም 3×2 ወይም 2×3 የ6 ሳጥኖች ብሎክ';

  @override
  String get gameModeRectanglesTouchingFreeDesc =>
      'ነጻውን የሚያካትት 3×2 ወይም 2×3 ብሎክ';

  @override
  String get gameModeRectanglesNotTouchingFreeDesc =>
      'ነጻውን የማያካትት 3×2 ወይም 2×3 ብሎክ';

  @override
  String get gameModeDiagonalDesc => 'ከማዕዘን ወደ ማዕዘን የሚወስድ ማንኛውም ዲያጎናል';

  @override
  String get gameModeFourCornersDesc => 'ሁሉም 4 የውጭ ማዕዘን ሳጥኖች';

  @override
  String get gameModeAllLinesDesc => 'ሁሉም ረድፎችና አምዶች ምልክት የተደረገባቸው';

  @override
  String get gameModeFullHouseDesc => 'ሁሉም 25 ሳጥኖች በካርቴላ ላይ ምልክት የተደረገባቸው';
}
