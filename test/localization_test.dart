import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareg_bingo/controllers/bingo_controller.dart';
import 'package:hareg_bingo/l10n/l10n.dart';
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

  test('language choice defaults to English, persists, and restores', () async {
    final BingoController controller = _emptyController();
    await controller.loadState();
    expect(controller.languageCode, 'en');

    await controller.setLanguageCode('am');
    expect(controller.languageCode, 'am');
    expect(CardStorage.loadLanguageCode(), 'am');

    final BingoController restored = _emptyController();
    await restored.loadState();
    expect(restored.languageCode, 'am');
  });

  test('unknown persisted language falls back to English', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      CardStorage.kLanguageCode: 'xx',
    });
    await CardStorage.setup();

    final BingoController controller = _emptyController();
    await controller.loadState();
    expect(controller.languageCode, 'en');
  });

  testWidgets('renders English, Tigrinya and Amharic copy', (
    WidgetTester tester,
  ) async {
    final BingoController controller = _emptyController();
    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Select Your Cartelas'), findsOneWidget);

    await controller.setLanguageCode('ti');
    await tester.pumpAndSettle();
    expect(find.text('ካርቴላታትካ ምረጽ'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('letter-mark-B')), findsOneWidget);
    expect(find.text('Select Your Cartelas'), findsNothing);

    await controller.setLanguageCode('am');
    await tester.pumpAndSettle();
    expect(find.text('ካርቴላዎችዎን ይምረጡ'), findsOneWidget);
    expect(find.text('የቢንጎ ካርቴላ(ዎች) አክል'), findsOneWidget);
  });

  testWidgets('language menu switches the UI and persists the choice', (
    WidgetTester tester,
  ) async {
    final BingoController controller = _emptyController();
    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tigrinya'));
    await tester.pumpAndSettle();

    expect(controller.languageCode, 'ti');
    expect(CardStorage.loadLanguageCode(), 'ti');
    expect(find.text('ካርቴላታትካ ምረጽ'), findsOneWidget);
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
    final BuildContext context = tester.element(find.text('ካርቴላታትካ ምረጽ'));
    expect(AppLocalizations.of(context).languageTigrinya, 'ትግርኛ');
    expect(MaterialLocalizations.of(context), isNotNull);
  });
}
