import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ti.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
    Locale('ti'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Hareg Bingo'**
  String get appTitle;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all'**
  String get deleteAll;

  /// No description provided for @resetMarks.
  ///
  /// In en, this message translates to:
  /// **'Reset Marks'**
  String get resetMarks;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @sortingModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sorting Mode'**
  String get sortingModeTitle;

  /// No description provided for @sortingModeHint.
  ///
  /// In en, this message translates to:
  /// **'Combine multiple conditions; applied in selection order.\nClosest to Game uses the selected game mode (falls back to most marked when no game is selected).'**
  String get sortingModeHint;

  /// No description provided for @sortedBy.
  ///
  /// In en, this message translates to:
  /// **'Sorted by {conditions}'**
  String sortedBy(String conditions);

  /// No description provided for @sortCartelaNo.
  ///
  /// In en, this message translates to:
  /// **'Cartela No'**
  String get sortCartelaNo;

  /// No description provided for @sortClosestToGame.
  ///
  /// In en, this message translates to:
  /// **'Closest to Game'**
  String get sortClosestToGame;

  /// No description provided for @sortLeastMarked.
  ///
  /// In en, this message translates to:
  /// **'Least Marked'**
  String get sortLeastMarked;

  /// No description provided for @cardNumberFontSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Number Font Size'**
  String get cardNumberFontSizeTitle;

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get decrease;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get increase;

  /// No description provided for @resetToDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get resetToDefault;

  /// No description provided for @pxValue.
  ///
  /// In en, this message translates to:
  /// **'{value} px'**
  String pxValue(String value);

  /// No description provided for @markingColorTitle.
  ///
  /// In en, this message translates to:
  /// **'Marking Color'**
  String get markingColorTitle;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageTigrinya.
  ///
  /// In en, this message translates to:
  /// **'Tigrinya'**
  String get languageTigrinya;

  /// No description provided for @languageAmharic.
  ///
  /// In en, this message translates to:
  /// **'Amharic'**
  String get languageAmharic;

  /// No description provided for @tooltipSortingMode.
  ///
  /// In en, this message translates to:
  /// **'Sorting Mode'**
  String get tooltipSortingMode;

  /// No description provided for @tooltipMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get tooltipMoreOptions;

  /// No description provided for @menuAddCards.
  ///
  /// In en, this message translates to:
  /// **'Add bingo card(s)'**
  String get menuAddCards;

  /// No description provided for @menuQuickMark.
  ///
  /// In en, this message translates to:
  /// **'Quick mark (1–75)'**
  String get menuQuickMark;

  /// No description provided for @menuResetGame.
  ///
  /// In en, this message translates to:
  /// **'Reset game'**
  String get menuResetGame;

  /// No description provided for @menuQr.
  ///
  /// In en, this message translates to:
  /// **'Card numbers QR'**
  String get menuQr;

  /// No description provided for @menuFontSize.
  ///
  /// In en, this message translates to:
  /// **'Card number font size'**
  String get menuFontSize;

  /// No description provided for @menuMarkingColor.
  ///
  /// In en, this message translates to:
  /// **'Marking color'**
  String get menuMarkingColor;

  /// No description provided for @menuDeleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all cards'**
  String get menuDeleteAll;

  /// No description provided for @menuLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get menuLanguage;

  /// No description provided for @menuTheme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get menuTheme;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get themeTitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @moreTitle.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreTitle;

  /// No description provided for @sectionGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get sectionGame;

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// No description provided for @sectionDanger.
  ///
  /// In en, this message translates to:
  /// **'Danger zone'**
  String get sectionDanger;

  /// No description provided for @longPressRemoveHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press a cartela to remove it.'**
  String get longPressRemoveHint;

  /// No description provided for @sortChipNone.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortChipNone;

  /// No description provided for @sortChipOne.
  ///
  /// In en, this message translates to:
  /// **'Sort: {label}'**
  String sortChipOne(String label);

  /// No description provided for @sortChipMany.
  ///
  /// In en, this message translates to:
  /// **'Sort: {count} rules'**
  String sortChipMany(int count);

  /// No description provided for @clearSort.
  ///
  /// In en, this message translates to:
  /// **'Clear sort'**
  String get clearSort;

  /// No description provided for @selectWinPattern.
  ///
  /// In en, this message translates to:
  /// **'Select win pattern'**
  String get selectWinPattern;

  /// No description provided for @gameModeSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Win Patterns'**
  String get gameModeSheetTitle;

  /// No description provided for @gameModeMultiHint.
  ///
  /// In en, this message translates to:
  /// **'Select one or more patterns. A cartela wins when any selected pattern is complete.'**
  String get gameModeMultiHint;

  /// No description provided for @noGame.
  ///
  /// In en, this message translates to:
  /// **'No game'**
  String get noGame;

  /// No description provided for @noGameDescription.
  ///
  /// In en, this message translates to:
  /// **'Disable win detection'**
  String get noGameDescription;

  /// No description provided for @noGamePattern.
  ///
  /// In en, this message translates to:
  /// **'No game pattern'**
  String get noGamePattern;

  /// No description provided for @winningCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Winning'**
  String winningCount(int count);

  /// No description provided for @nearWinCount.
  ///
  /// In en, this message translates to:
  /// **'Near win: {count}'**
  String nearWinCount(int count);

  /// No description provided for @winPatternsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Win Pattern} other{{count} Win Patterns}}'**
  String winPatternsCount(int count);

  /// No description provided for @cartelaCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cartela} other{{count} cartelas}}'**
  String cartelaCount(int count);

  /// No description provided for @bingoCount.
  ///
  /// In en, this message translates to:
  /// **'{count} BINGO'**
  String bingoCount(int count);

  /// No description provided for @syncedTap.
  ///
  /// In en, this message translates to:
  /// **'Synced tap across cards'**
  String get syncedTap;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Your Cartelas'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add one or more cartela numbers (1–20000). Marking a number on any cartela automatically marks it across all your active cartelas.'**
  String get emptyBody;

  /// No description provided for @addCardsButton.
  ///
  /// In en, this message translates to:
  /// **'Add Bingo Card(s)'**
  String get addCardsButton;

  /// No description provided for @addCardsShort.
  ///
  /// In en, this message translates to:
  /// **'Add Cards'**
  String get addCardsShort;

  /// No description provided for @newRoundShort.
  ///
  /// In en, this message translates to:
  /// **'New Round'**
  String get newRoundShort;

  /// No description provided for @markNumberShort.
  ///
  /// In en, this message translates to:
  /// **'Mark #'**
  String get markNumberShort;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @quickMarkTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Mark (1–75)'**
  String get quickMarkTitle;

  /// No description provided for @quickMarkHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any number to mark or unmark it across all selected cartelas.'**
  String get quickMarkHint;

  /// No description provided for @letterNumbersTitle.
  ///
  /// In en, this message translates to:
  /// **'{letter} Numbers'**
  String letterNumbersTitle(String letter);

  /// No description provided for @toGo.
  ///
  /// In en, this message translates to:
  /// **'{count} to go'**
  String toGo(int count);

  /// No description provided for @celebrationTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to continue'**
  String get celebrationTapHint;

  /// No description provided for @addedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 cartela} other{Added {count} cartelas}}'**
  String addedCount(int count);

  /// No description provided for @alreadyActive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 already active} other{{count} already active}}'**
  String alreadyActive(int count);

  /// No description provided for @missingCartela.
  ///
  /// In en, this message translates to:
  /// **'missing #{cartelaNo}'**
  String missingCartela(int cartelaNo);

  /// No description provided for @removedCartela.
  ///
  /// In en, this message translates to:
  /// **'Removed Cartela #{cartelaNo}'**
  String removedCartela(int cartelaNo);

  /// No description provided for @noCardsToDelete.
  ///
  /// In en, this message translates to:
  /// **'No cards to delete'**
  String get noCardsToDelete;

  /// No description provided for @allCardsDeleted.
  ///
  /// In en, this message translates to:
  /// **'All cards deleted'**
  String get allCardsDeleted;

  /// No description provided for @newRoundReset.
  ///
  /// In en, this message translates to:
  /// **'New round — marks reset'**
  String get newRoundReset;

  /// No description provided for @bingoAnnounce.
  ///
  /// In en, this message translates to:
  /// **'BINGO! Cartela #{cartelaNo} ({kind})'**
  String bingoAnnounce(int cartelaNo, String kind);

  /// No description provided for @bingoMulti.
  ///
  /// In en, this message translates to:
  /// **'BINGO on {count} cartelas: {numbers}'**
  String bingoMulti(int count, String numbers);

  /// No description provided for @errorParsingCard.
  ///
  /// In en, this message translates to:
  /// **'Error parsing card {cartelaNo}'**
  String errorParsingCard(int cartelaNo);

  /// No description provided for @unlockedQr.
  ///
  /// In en, this message translates to:
  /// **'Unlocked! QR feature enabled.'**
  String get unlockedQr;

  /// No description provided for @addCardsFirst.
  ///
  /// In en, this message translates to:
  /// **'Add bingo cards first'**
  String get addCardsFirst;

  /// No description provided for @addCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Bingo Card(s)'**
  String get addCardTitle;

  /// No description provided for @addCardHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 12 or 40-68'**
  String get addCardHint;

  /// No description provided for @addCardLabel.
  ///
  /// In en, this message translates to:
  /// **'Cartela number(s)'**
  String get addCardLabel;

  /// No description provided for @addCardError.
  ///
  /// In en, this message translates to:
  /// **'Enter valid cartela numbers or ranges (1–20000)'**
  String get addCardError;

  /// No description provided for @addCardHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter one cartela or range per field. Any cartela from 1 to 20000.'**
  String get addCardHelp;

  /// No description provided for @cartelaRowLabel.
  ///
  /// In en, this message translates to:
  /// **'Cartela {index}'**
  String cartelaRowLabel(int index);

  /// No description provided for @cartelaSummary.
  ///
  /// In en, this message translates to:
  /// **'Cartelas: {count} · Numbers: {numbers}'**
  String cartelaSummary(int count, int numbers);

  /// No description provided for @removeCartelaRow.
  ///
  /// In en, this message translates to:
  /// **'Remove this cartela row'**
  String get removeCartelaRow;

  /// No description provided for @deleteCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Card?'**
  String get deleteCardTitle;

  /// No description provided for @deleteCardBody.
  ///
  /// In en, this message translates to:
  /// **'Cartela No. {cartelaNo} will be removed from this game.'**
  String deleteCardBody(int cartelaNo);

  /// No description provided for @deleteAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete All Cards?'**
  String get deleteAllTitle;

  /// No description provided for @deleteAllBody.
  ///
  /// In en, this message translates to:
  /// **'This will permanently remove every bingo card.'**
  String get deleteAllBody;

  /// No description provided for @newRoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Start New Round?'**
  String get newRoundTitle;

  /// No description provided for @newRoundBody.
  ///
  /// In en, this message translates to:
  /// **'This clears all marked numbers and resets the caller history while keeping your cartelas.'**
  String get newRoundBody;

  /// No description provided for @resetGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Game?'**
  String get resetGameTitle;

  /// No description provided for @resetGameBody.
  ///
  /// In en, this message translates to:
  /// **'This clears all marked numbers and starts a fresh game with the same cartelas.'**
  String get resetGameBody;

  /// No description provided for @resetGameAction.
  ///
  /// In en, this message translates to:
  /// **'Reset Game'**
  String get resetGameAction;

  /// No description provided for @resetGameDone.
  ///
  /// In en, this message translates to:
  /// **'Game reset — marks cleared'**
  String get resetGameDone;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter Password'**
  String get enterPassword;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @incorrectPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password'**
  String get incorrectPassword;

  /// No description provided for @qrTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Numbers QR ({cartelaNo})'**
  String qrTitle(int cartelaNo);

  /// No description provided for @cartelaNoLabel.
  ///
  /// In en, this message translates to:
  /// **'Cartela No. {cartelaNo}'**
  String cartelaNoLabel(int cartelaNo);

  /// No description provided for @qrHelp.
  ///
  /// In en, this message translates to:
  /// **'Scanning decodes the asset-layout JSON of this card (id, cartela_no, bingo_numbers).'**
  String get qrHelp;

  /// No description provided for @cartelaHeader.
  ///
  /// In en, this message translates to:
  /// **'Cartela #{cartelaNo}'**
  String cartelaHeader(String cartelaNo);

  /// No description provided for @freeCell.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get freeCell;

  /// No description provided for @bingo.
  ///
  /// In en, this message translates to:
  /// **'BINGO'**
  String get bingo;

  /// No description provided for @removeCartelaTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove cartela {cartelaNo}'**
  String removeCartelaTooltip(int cartelaNo);

  /// No description provided for @cellSemanticsFree.
  ///
  /// In en, this message translates to:
  /// **'Cartela {cartelaNo}, Free space'**
  String cellSemanticsFree(int cartelaNo);

  /// No description provided for @cellSemantics.
  ///
  /// In en, this message translates to:
  /// **'Cartela {cartelaNo}, {letter} {number}, {state}'**
  String cellSemantics(
    int cartelaNo,
    String letter,
    String number,
    String state,
  );

  /// No description provided for @marked.
  ///
  /// In en, this message translates to:
  /// **'marked'**
  String get marked;

  /// No description provided for @unmarked.
  ///
  /// In en, this message translates to:
  /// **'unmarked'**
  String get unmarked;

  /// No description provided for @gameModeHorizontalAny.
  ///
  /// In en, this message translates to:
  /// **'Horizontal - Any'**
  String get gameModeHorizontalAny;

  /// No description provided for @gameModeHorizontalTouchingFree.
  ///
  /// In en, this message translates to:
  /// **'Horizontal - Touching Free'**
  String get gameModeHorizontalTouchingFree;

  /// No description provided for @gameModeHorizontalNotTouchingFree.
  ///
  /// In en, this message translates to:
  /// **'Horizontal - Not Touching Free'**
  String get gameModeHorizontalNotTouchingFree;

  /// No description provided for @gameModeVerticalAny.
  ///
  /// In en, this message translates to:
  /// **'Vertical - Any'**
  String get gameModeVerticalAny;

  /// No description provided for @gameModeVerticalTouchingFree.
  ///
  /// In en, this message translates to:
  /// **'Vertical - Touching Free'**
  String get gameModeVerticalTouchingFree;

  /// No description provided for @gameModeVerticalNotTouchingFree.
  ///
  /// In en, this message translates to:
  /// **'Vertical - Not Touching Free'**
  String get gameModeVerticalNotTouchingFree;

  /// No description provided for @gameModeSquaresAny.
  ///
  /// In en, this message translates to:
  /// **'Squares - Any'**
  String get gameModeSquaresAny;

  /// No description provided for @gameModeSquaresTouchingFree.
  ///
  /// In en, this message translates to:
  /// **'Squares - Touching Free'**
  String get gameModeSquaresTouchingFree;

  /// No description provided for @gameModeSquaresNotTouchingFree.
  ///
  /// In en, this message translates to:
  /// **'Squares - Not Touching Free'**
  String get gameModeSquaresNotTouchingFree;

  /// No description provided for @gameModeRectanglesAny.
  ///
  /// In en, this message translates to:
  /// **'Rectangles - Any'**
  String get gameModeRectanglesAny;

  /// No description provided for @gameModeRectanglesTouchingFree.
  ///
  /// In en, this message translates to:
  /// **'Rectangles - Touching Free'**
  String get gameModeRectanglesTouchingFree;

  /// No description provided for @gameModeRectanglesNotTouchingFree.
  ///
  /// In en, this message translates to:
  /// **'Rectangles - Not Touching Free'**
  String get gameModeRectanglesNotTouchingFree;

  /// No description provided for @gameModeDiagonal.
  ///
  /// In en, this message translates to:
  /// **'Diagonal'**
  String get gameModeDiagonal;

  /// No description provided for @gameModeFourCorners.
  ///
  /// In en, this message translates to:
  /// **'Four Corners'**
  String get gameModeFourCorners;

  /// No description provided for @gameModeAllLines.
  ///
  /// In en, this message translates to:
  /// **'All Lines'**
  String get gameModeAllLines;

  /// No description provided for @gameModeFullHouse.
  ///
  /// In en, this message translates to:
  /// **'Full House'**
  String get gameModeFullHouse;

  /// No description provided for @gameModeHorizontalAnyDesc.
  ///
  /// In en, this message translates to:
  /// **'Any complete 5-cell row'**
  String get gameModeHorizontalAnyDesc;

  /// No description provided for @gameModeHorizontalTouchingFreeDesc.
  ///
  /// In en, this message translates to:
  /// **'Middle row through the FREE centre'**
  String get gameModeHorizontalTouchingFreeDesc;

  /// No description provided for @gameModeHorizontalNotTouchingFreeDesc.
  ///
  /// In en, this message translates to:
  /// **'Any row except the middle row'**
  String get gameModeHorizontalNotTouchingFreeDesc;

  /// No description provided for @gameModeVerticalAnyDesc.
  ///
  /// In en, this message translates to:
  /// **'Any complete 5-cell column'**
  String get gameModeVerticalAnyDesc;

  /// No description provided for @gameModeVerticalTouchingFreeDesc.
  ///
  /// In en, this message translates to:
  /// **'N column through the FREE centre'**
  String get gameModeVerticalTouchingFreeDesc;

  /// No description provided for @gameModeVerticalNotTouchingFreeDesc.
  ///
  /// In en, this message translates to:
  /// **'Any column except the N column'**
  String get gameModeVerticalNotTouchingFreeDesc;

  /// No description provided for @gameModeSquaresAnyDesc.
  ///
  /// In en, this message translates to:
  /// **'Any 2×2 block of 4 cells'**
  String get gameModeSquaresAnyDesc;

  /// No description provided for @gameModeSquaresTouchingFreeDesc.
  ///
  /// In en, this message translates to:
  /// **'2×2 block including the FREE centre'**
  String get gameModeSquaresTouchingFreeDesc;

  /// No description provided for @gameModeSquaresNotTouchingFreeDesc.
  ///
  /// In en, this message translates to:
  /// **'2×2 block without the FREE centre'**
  String get gameModeSquaresNotTouchingFreeDesc;

  /// No description provided for @gameModeRectanglesAnyDesc.
  ///
  /// In en, this message translates to:
  /// **'Any 3×2 or 2×3 block of 6 cells'**
  String get gameModeRectanglesAnyDesc;

  /// No description provided for @gameModeRectanglesTouchingFreeDesc.
  ///
  /// In en, this message translates to:
  /// **'3×2 or 2×3 block including FREE'**
  String get gameModeRectanglesTouchingFreeDesc;

  /// No description provided for @gameModeRectanglesNotTouchingFreeDesc.
  ///
  /// In en, this message translates to:
  /// **'3×2 or 2×3 block without FREE'**
  String get gameModeRectanglesNotTouchingFreeDesc;

  /// No description provided for @gameModeDiagonalDesc.
  ///
  /// In en, this message translates to:
  /// **'Either corner-to-corner diagonal'**
  String get gameModeDiagonalDesc;

  /// No description provided for @gameModeFourCornersDesc.
  ///
  /// In en, this message translates to:
  /// **'All 4 outer corner cells'**
  String get gameModeFourCornersDesc;

  /// No description provided for @gameModeAllLinesDesc.
  ///
  /// In en, this message translates to:
  /// **'Every row and column marked'**
  String get gameModeAllLinesDesc;

  /// No description provided for @gameModeFullHouseDesc.
  ///
  /// In en, this message translates to:
  /// **'All 25 cells on the cartela marked'**
  String get gameModeFullHouseDesc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en', 'ti'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
    case 'ti':
      return AppLocalizationsTi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
