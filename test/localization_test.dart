import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareg_bingo/controllers/bingo_controller.dart';
import 'package:hareg_bingo/l10n/l10n.dart';
import 'package:hareg_bingo/logic/game_engine.dart';
import 'package:hareg_bingo/main.dart';
import 'package:hareg_bingo/models/bingo_card.dart';
import 'package:hareg_bingo/services/card_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

BingoController _emptyController() {
  return BingoController(libraryLoader: () async => const <BingoCard>[]);
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await CardStorage.setup();
  });

  test(
    'language choice defaults to Tigrinya, persists, and restores',
    () async {
      final BingoController controller = _emptyController();
      await controller.loadState();
      expect(controller.languageCode, 'ti');
      expect(CardStorage.loadLanguageCode(), 'ti');

      await controller.setLanguageCode('en');
      expect(controller.languageCode, 'en');
      expect(CardStorage.loadLanguageCode(), 'en');

      final BingoController restored = _emptyController();
      await restored.loadState();
      expect(restored.languageCode, 'en');
    },
  );

  test('unknown persisted language falls back to Tigrinya', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      CardStorage.kLanguageCode: 'xx',
    });
    await CardStorage.setup();

    final BingoController controller = _emptyController();
    await controller.loadState();
    expect(controller.languageCode, 'ti');
  });

  test('language names stay untranslated across all locales', () async {
    const Map<String, String> expected = <String, String>{
      'en': 'English',
      'ti': 'ትግርኛ',
      'am': 'አማርኛ',
    };
    expected.forEach((String code, String name) {
      expect(languageName(code), name);
    });
    for (final String localeCode in appLanguageCodes) {
      final AppLocalizations l10n = await AppLocalizations.delegate.load(
        Locale(localeCode),
      );
      expect(l10n, isNotNull);
      expect(languageName('en'), 'English');
      expect(languageName('ti'), 'ትግርኛ');
      expect(languageName('am'), 'አማርኛ');
    }
  });

  test('every win mode has a localized label and description', () async {
    for (final String code in appLanguageCodes) {
      final AppLocalizations l10n = await AppLocalizations.delegate.load(
        Locale(code),
      );
      for (final GameMode mode in GameMode.values) {
        expect(
          mode.localizedLabel(l10n).trim(),
          isNotEmpty,
          reason: 'missing label for ${mode.name} in $code',
        );
        expect(
          mode.localizedDescription(l10n).trim(),
          isNotEmpty,
          reason: 'missing description for ${mode.name} in $code',
        );
      }
    }
  });

  test('every win mode has a unique localized label and description', () async {
    for (final String code in appLanguageCodes) {
      final AppLocalizations l10n = await AppLocalizations.delegate.load(
        Locale(code),
      );
      final Iterable<GameMode> modes = GameMode.values;
      final List<String> labels = modes
          .map((GameMode mode) => mode.localizedLabel(l10n))
          .toList();
      final List<String> descriptions = modes
          .map((GameMode mode) => mode.localizedDescription(l10n))
          .toList();
      expect(labels.toSet(), hasLength(labels.length), reason: code);
      expect(
        descriptions.toSet(),
        hasLength(descriptions.length),
        reason: code,
      );
    }
  });

  test('Amharic and Tigrinya translations use the ፀ family', () {
    for (final String path in <String>[
      'lib/l10n/app_am.arb',
      'lib/l10n/app_ti.arb',
    ]) {
      final String content = File(path).readAsStringSync();
      for (final String char in 'ጸጹጺጻጼጽጾጿ'.split('')) {
        expect(content.contains(char), isFalse, reason: '$path contains $char');
      }
    }
  });

  test('Tigrinya win patterns use Hbret Bingo dropdown names', () async {
    final AppLocalizations ti = await AppLocalizations.delegate.load(
      const Locale('ti'),
    );
    const Map<GameMode, String> hbretLabels = <GameMode, String>{
      GameMode.bigX: 'ዓባዪ ኤክስ',
      GameMode.twoTsNoOverlap: '2 ኣናእሽተይ ቲ',
      GameMode.bigPlus: 'ዓባዪ መስቀል',
      GameMode.bigH: 'ዓብዪ ኤች',
      GameMode.bigL: 'ነፀላ ፊደል ገ',
      GameMode.threeByThreeSquareBorder: '3ብ3 ትርብዒት',
      GameMode.diagonalFromCenter: '3 መስመራት ካብ ሓደ ኣንጎሎ',
      GameMode.twoSmallHsNoOverlap: '2 ኣናእሽተይ ኤች',
      GameMode.twoXsOverlapping: '2 ኣናእሽተይ ኤክስ',
      GameMode.twoPlusNoOverlap: '2 ኣናእሽተይ መስቀል',
      GameMode.threeHorizontalLines: '3 አግድም መስመር',
      GameMode.threeVerticalLines: '3 ቁም መስመር',
      GameMode.twoRightAngleTriangles: '2 ኣናእሽተይ ስሉስ ኩርናዕ',
      GameMode.bigRightAngleTriangle: 'ዓባዪ ስሉስ ኩርናዕ',
      GameMode.fourByFourRightAngleTriangle: '4ብ4 ስሉስ ኩርናዕ',
      GameMode.oneHAndOneRectangle: 'ርቡዕ ኩርናዕ ኤች',
      GameMode.oneHAndOneSquare: 'ስኴር ኤች',
      GameMode.twoRectangles: '2 ርቡዕ ኩርናዕ',
      GameMode.twoSquares: '2 ስኴር',
      GameMode.bigT: 'ዓባዪ ቲ',
      GameMode.threeByFourRectangle: '3ብ4 ርቡዕ ኩርናዕ',
      GameMode.bigLHuggingL: 'ድርብ ፊደል ገ',
      GameMode.threeSquares: '3 ስኴር',
      GameMode.bigIsoscelesTriangle: 'ሸዲድ ኣይሶስለስ ኩርናዕ',
      GameMode.bigIsoscelesAndSquare: 'ሸዲድ ኣይሶስለስ ስኴር',
      GameMode.bigIsoscelesAndLine: 'ሸዲድ ኣይሶስለስ መስመር',
      GameMode.bigIsoscelesAndSmallT: 'ሸዲድ ኣይሶስለስ ምስ ቲ',
      GameMode.bigIsoscelesAndSmallPlus: 'ሸዲድ ኣይሶስለስ ምስ መስቀል',
      GameMode.bigYShape: 'Y ቅርፅ',
      GameMode.bigFilledYShape: 'ሸዲድ ኣይሶስለስ Y',
      GameMode.fourByFourTriangleAndSquare: '4ብ4 ስሉስ ኩርናዕ + ስኴር',
      GameMode.hAndPlus: 'ኤች + መስቀል',
      GameMode.hAndT: 'ኤች + T',
      GameMode.hAnd3x3Triangle: 'ኤች + 3ብ3 ስሉስ ኩርናዕ',
      GameMode.plusAnd3x3Triangle: 'መስቀል + 3ብ3 ስሉስ ኩርናዕ',
      GameMode.rectangleAnd3x3Triangle: 'ርቡዕ + 3ብ3 ስሉስ ኩርናዕ',
      GameMode.lineAnd3x3Square: '1 መስመር + 3ብ3 ስኴር',
      GameMode.fourSquares: '4 ስኴር',
      GameMode.threeByThreeSquareAndThreeCorners: '3ብ3 ስኴር + 3 ኣንጎሎ',
      GameMode.twoRectanglesAndTwoCorners: '2 ርቡዕ + 2 ኣንጎሎ',
      GameMode.twoSquaresAndOnePlus: '2 ስኴር + 1 መስቀል',
      GameMode.oneTAndTwoSquares: '1 T + 2 ስኴር',
      GameMode.oneTriangleAndTwoSquares: '1 ስሉስ ኩርናዕ + 2 ስኴር',
      GameMode.twoTrianglesAndOneCorner: '2 ስሉስ ኩርናዕ + 1 ኣንጎሎ',
      GameMode.isoTriangleAndThreeCorners: 'ኣይሶስለስ + 3 ኣንጎሎ',
      GameMode.oneHAndTwoSquares: '1 ኤች + 2 ስኴር',
      GameMode.filledYAndOneCorner: 'ሸዲድ ኣይሶስለስ Y + 1 ኣንጎሎ',
      GameMode.twoRectanglesAndOneCorner: '2 ርቡዕ + 1 ኣንጎሎ',
      GameMode.isoTriangleAndTwoCorners: 'ኣይሶስለስ + 2 ኣንጎሎ',
      GameMode.twoPlusAndTwoCorners: '2 መስቀል + 2 ኣንጎሎ',
      GameMode.oneHAndOneLine: '1 ኤች + 1 መስመር',
    };
    hbretLabels.forEach((GameMode mode, String label) {
      expect(mode.localizedLabel(ti), label, reason: mode.name);
    });
  });

  testWidgets('renders English, Tigrinya and Amharic copy', (
    WidgetTester tester,
  ) async {
    final BingoController controller = _emptyController();
    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    // Tigrinya is the default UI language.
    expect(find.text('ካርቴላታትካ ኣመዝግብ'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('letter-mark-B')), findsOneWidget);

    await controller.setLanguageCode('en');
    await tester.pumpAndSettle();
    expect(find.text('Select Your Cartelas'), findsOneWidget);
    expect(find.text('ካርቴላታትካ ኣመዝግብ'), findsNothing);

    await controller.setLanguageCode('am');
    await tester.pumpAndSettle();
    expect(find.text('ካርቴላዎችዎን ይምረጡ'), findsOneWidget);
    expect(find.text('የቢንጎ ካርቴላ(ዎች) አክል'), findsOneWidget);
  });

  testWidgets('language menu switches the UI and keeps native language names', (
    WidgetTester tester,
  ) async {
    final BingoController controller = _emptyController();
    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ቋንቋ'));
    await tester.pumpAndSettle();

    expect(find.text('English'), findsOneWidget);
    expect(find.text('ትግርኛ'), findsWidgets);
    expect(find.text('አማርኛ'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('language-option-en')));
    await tester.pumpAndSettle();
    expect(controller.languageCode, 'en');
    expect(CardStorage.loadLanguageCode(), 'en');
    expect(find.text('Select Your Cartelas'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();
    expect(find.text('English'), findsOneWidget);
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();

    expect(find.text('English'), findsOneWidget);
    expect(find.text('ትግርኛ'), findsOneWidget);
    expect(find.text('አማርኛ'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('language-option-am')));
    await tester.pumpAndSettle();
    expect(controller.languageCode, 'am');
    expect(find.text('ካርቴላዎችዎን ይምረጡ'), findsOneWidget);
  });

  test('appearance defaults to system, persists, and restores', () async {
    final BingoController controller = _emptyController();
    await controller.loadState();
    expect(controller.themeModeCode, 'system');
    expect(CardStorage.defaultThemeModeCode, 'system');

    await controller.setThemeModeCode('light');
    expect(controller.themeModeCode, 'light');
    expect(CardStorage.loadThemeModeCode(), 'light');

    final BingoController restored = _emptyController();
    await restored.loadState();
    expect(restored.themeModeCode, 'light');
  });

  test('unknown persisted appearance falls back to system', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      CardStorage.kThemeMode: 'neon',
    });
    await CardStorage.setup();

    final BingoController controller = _emptyController();
    await controller.loadState();
    expect(controller.themeModeCode, 'system');
  });

  testWidgets('appearance menu switches theme and applies it', (
    WidgetTester tester,
  ) async {
    final BingoController controller = _emptyController();
    await controller.setLanguageCode('en');
    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    MaterialApp app() => tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app().themeMode, ThemeMode.system);

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();

    expect(controller.themeModeCode, 'light');
    expect(CardStorage.loadThemeModeCode(), 'light');
    expect(app().themeMode, ThemeMode.light);
  });

  testWidgets('Tigrinya locale resolves framework delegates without errors', (
    WidgetTester tester,
  ) async {
    final BingoController controller = _emptyController();
    await controller.loadState();
    await controller.setLanguageCode('ti');

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final BuildContext context = tester.element(find.text('ካርቴላታትካ ኣመዝግብ'));
    expect(AppLocalizations.of(context).languageTitle, 'ቋንቋ');
    expect(MaterialLocalizations.of(context), isNotNull);
  });
}
