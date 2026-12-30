import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareg_bingo/controllers/bingo_controller.dart';
import 'package:hareg_bingo/dialogs/add_card_dialog.dart';
import 'package:hareg_bingo/logic/game_engine.dart';
import 'package:hareg_bingo/main.dart';
import 'package:hareg_bingo/models/bingo_card.dart';
import 'package:hareg_bingo/services/card_storage.dart';
import 'package:hareg_bingo/theme/app_theme.dart';
import 'package:hareg_bingo/widgets/bingo_card_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

BingoCard _card(int cartelaNo, List<int> bCol) {
  return BingoCard(
    id: cartelaNo,
    cartelaNo: cartelaNo,
    numbers: <int>[
      bCol[0], 16, 31, 46, 61, //
      bCol[1], 17, 32, 47, 62, //
      bCol[2], 18, 0, 48, 63, //
      bCol[3], 19, 33, 49, 64, //
      bCol[4], 20, 34, 50, 65, //
    ],
  );
}

void main() {
  late List<BingoCard> sampleLibrary;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await CardStorage.setup();
    sampleLibrary = <BingoCard>[
      _card(20000, <int>[7, 8, 9, 10, 11]),
      _card(2, <int>[12, 7, 13, 14, 15]),
      _card(3, <int>[1, 2, 3, 4, 5]),
      _card(4, <int>[6, 7, 8, 9, 10]),
    ];
  });

  Future<BingoController> buildController({String language = 'en'}) async {
    final BingoController controller = BingoController(
      libraryLoader: () async => sampleLibrary,
    );
    await controller.setLanguageCode(language);
    return controller;
  }

  Finder numberBalls() => find.byWidgetPredicate((Widget widget) {
    final Key? key = widget.key;
    return key is ValueKey<String> && key.value.startsWith('number-ball-');
  });

  testWidgets('starts with empty onboarding and BINGO letter dock', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Select Your Cartelas'), findsOneWidget);
    expect(find.text('Add Bingo Card(s)'), findsOneWidget);
    for (final String letter in <String>['B', 'I', 'N', 'G', 'O']) {
      expect(
        find.byKey(ValueKey<String>('letter-mark-$letter')),
        findsOneWidget,
      );
    }
    expect(find.text('1–15'), findsOneWidget);
    expect(find.text('61–75'), findsOneWidget);
  });

  testWidgets('Add dialog adds a cartela live and board updates behind it', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('empty-add-cards')));
    await tester.pumpAndSettle();
    expect(find.byType(AddCardDialog), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('cartela-input')),
      '2',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('cartela-add-button')));
    await tester.pumpAndSettle();

    // Dialog remains open while the added card appears on the board behind it.
    expect(find.byType(AddCardDialog), findsOneWidget);
    expect(controller.cards.map((BingoCard c) => c.cartelaNo), contains(2));
    expect(find.byType(BingoCardWidget), findsOneWidget);
    expect(find.text('Select Your Cartelas'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey<String>('cartela-dismiss-button')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AddCardDialog), findsNothing);
    expect(find.byType(BingoCardWidget), findsOneWidget);
  });

  testWidgets(
    'responsive grid places 2 cards side-by-side on phone and 4 on wide screen',
    (WidgetTester tester) async {
      final BingoController controller = await buildController();
      await controller.loadState();
      await controller.addCartelas(<int>[20000, 2, 3, 4]);

      // Phone portrait width (390x844) -> 2 columns.
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(HaregBingoApp(controller: controller));
      await tester.pumpAndSettle();

      final Finder cardFinder = find.byType(BingoCardWidget);
      expect(cardFinder, findsNWidgets(4));

      final Offset card1Pos = tester.getTopLeft(cardFinder.at(0));
      final Offset card2Pos = tester.getTopLeft(cardFinder.at(1));
      final Offset card3Pos = tester.getTopLeft(cardFinder.at(2));
      expect(card1Pos.dy, closeTo(card2Pos.dy, 0.1));
      expect(card2Pos.dx, greaterThan(card1Pos.dx));
      expect(card3Pos.dy, greaterThan(card1Pos.dy));

      // Tablet/desktop width (960x800) -> 4 columns on one row.
      tester.view.physicalSize = const Size(960, 800);
      await tester.pumpAndSettle();

      final Offset wideCard1 = tester.getTopLeft(cardFinder.at(0));
      final Offset wideCard4 = tester.getTopLeft(cardFinder.at(3));
      expect(wideCard1.dy, closeTo(wideCard4.dy, 0.1));
      expect(wideCard4.dx, greaterThan(wideCard1.dx));
    },
  );

  testWidgets(
    'tapping a number on one card marks it across all matching cards',
    (WidgetTester tester) async {
      final BingoController controller = await buildController();
      await controller.loadState();
      await controller.addCartelas(<int>[20000, 2]);

      tester.view.physicalSize = const Size(412, 892);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(HaregBingoApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('0/24'), findsNWidgets(2));

      Finder sevenOnCard(int cartelaNo) => find.descendant(
        of: find.byKey(ValueKey<int>(cartelaNo)),
        matching: find.text('7'),
      );

      // Number 7 appears on both Card #20000 and Card #2.
      await tester.tap(sevenOnCard(20000));
      await tester.pumpAndSettle();

      expect(find.text('1/24'), findsNWidgets(2));
      expect(controller.marksFor(20000), contains(0));
      expect(controller.marksFor(2), contains(5));

      // Tapping 7 on the second card unmarks both.
      await tester.tap(sevenOnCard(2));
      await tester.pumpAndSettle();

      expect(find.text('0/24'), findsNWidgets(2));
    },
  );

  testWidgets('header last-called strip follows the three most recent marks', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await controller.loadState();
    await controller.addCartelas(<int>[20000, 2]);

    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('last-called-strip')),
      findsOneWidget,
    );

    Finder cellOnFirstCard(String value) => find.descendant(
      of: find.byKey(const ValueKey<int>(20000)),
      matching: find.text(value),
    );

    for (final String value in <String>['7', '16', '31', '46']) {
      await tester.tap(cellOnFirstCard(value));
      await tester.pumpAndSettle();
    }

    expect(controller.lastCalledNumbers, <int>[46, 31, 16]);
    expect(
      find.byKey(const ValueKey<String>('last-called-ball-7')),
      findsNothing,
    );
    expect(
      tester
          .getSize(find.byKey(const ValueKey<String>('last-called-ball-46')))
          .width,
      32,
    );
    expect(
      tester
          .getSize(find.byKey(const ValueKey<String>('last-called-ball-31')))
          .width,
      25,
    );
    expect(
      tester
          .getSize(find.byKey(const ValueKey<String>('last-called-ball-16')))
          .width,
      20,
    );

    // Unmarking 46 promotes 31 to the large leading slot.
    await tester.tap(cellOnFirstCard('46'));
    await tester.pumpAndSettle();
    expect(controller.lastCalledNumbers, <int>[31, 16]);
    expect(
      find.byKey(const ValueKey<String>('last-called-ball-46')),
      findsNothing,
    );
    expect(
      tester
          .getSize(find.byKey(const ValueKey<String>('last-called-ball-31')))
          .width,
      32,
    );
  });

  testWidgets(
    'renders cleanly in dark mode with win highlight and zero overflow',
    (WidgetTester tester) async {
      final BingoController controller = await buildController();
      await controller.loadState();
      await controller.setGameMode(0); // Horizontal - Any
      await controller.addCartelas(<int>[20000, 2]);
      await controller.setMarkingColor(const Color(0xFFF9A825)); // bright amber

      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            platformBrightness: Brightness.dark,
            textScaler: TextScaler.linear(1.25),
          ),
          child: HaregBingoApp(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      for (final String numLabel in <String>['7', '16', '31', '46', '61']) {
        await tester.tap(find.text(numLabel).first);
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(find.text('1 Winning'), findsOneWidget);
      expect(find.text('BINGO'), findsOneWidget);
      expect(controller.winningCardsCount, 1);
    },
  );

  testWidgets('Quick Mark marks, closes the sheet, and toggles back off', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await controller.loadState();
    await controller.addCartelas(<int>[20000, 2]);

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    // Both sample cards contain the number 7 in the B column.
    await tester.tap(find.byKey(const ValueKey<String>('letter-mark-B')));
    await tester.pumpAndSettle();
    expect(find.text('B Numbers'), findsOneWidget);
    expect(find.text('Done'), findsNothing);
    expect(numberBalls(), findsNWidgets(15));
    expect(find.byKey(const ValueKey<String>('number-ball-16')), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('number-ball-7')));
    await tester.pumpAndSettle();

    expect(find.text('B Numbers'), findsNothing);
    expect(controller.isNumberMarkedOnAnyCard(7), isTrue);
    expect(controller.marksFor(20000), contains(0));
    expect(controller.marksFor(2), contains(5));

    // No circular overlay is painted on marked cartela cells.
    expect(
      find.descendant(
        of: find.byType(BingoCardWidget),
        matching: find.byWidgetPredicate(
          (Widget widget) =>
              widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).shape == BoxShape.circle,
        ),
      ),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey<String>('letter-mark-B')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('number-ball-7')));
    await tester.pumpAndSettle();

    expect(find.text('B Numbers'), findsNothing);
    expect(controller.isNumberMarkedOnAnyCard(7), isFalse);
    expect(controller.marksFor(20000), isNot(contains(0)));
    expect(controller.marksFor(2), isNot(contains(5)));
  });

  testWidgets('picking a number absent from the cartelas reports it', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await controller.loadState();
    await controller.addCartelas(<int>[20000]);

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    // 51 is in the G pool but none of the sample cards carry it.
    await tester.tap(find.byKey(const ValueKey<String>('letter-mark-G')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('number-ball-51')));
    await tester.pumpAndSettle();

    expect(find.text('G Numbers'), findsNothing);
    expect(find.text('Number 51 is not on your cartelas.'), findsOneWidget);
  });

  testWidgets('each BINGO letter opens only its own number range', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await controller.loadState();
    await controller.addCartelas(<int>[20000]);

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('letter-mark-O')));
    await tester.pumpAndSettle();
    expect(find.text('O Numbers'), findsOneWidget);
    expect(numberBalls(), findsNWidgets(15));
    expect(
      find.byKey(const ValueKey<String>('number-ball-61')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('number-ball-75')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('number-ball-60')), findsNothing);
  });

  testWidgets('Quick Mark prompts to add cards when none are active', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await controller.loadState();

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('letter-mark-N')));
    await tester.pumpAndSettle();

    expect(find.text('Add bingo cards first'), findsOneWidget);
    expect(find.text('N Numbers'), findsNothing);
  });

  testWidgets('menu omits QR and font size, and offers Reset Game', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await controller.loadState();

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Card numbers QR'), findsNothing);
    expect(find.text('Card number font size'), findsNothing);
    expect(find.text('Reset game'), findsOneWidget);
    expect(find.text('Quick mark (1–75)'), findsNothing);
  });

  testWidgets('Reset Game clears marks from the menu', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await controller.loadState();
    await controller.addCartelas(<int>[20000]);

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('7').first);
    await tester.pumpAndSettle();
    expect(controller.isNumberMarkedOnAnyCard(7), isTrue);

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset game'));
    await tester.pumpAndSettle();
    expect(find.text('Reset Game?'), findsOneWidget);

    await tester.tap(find.text('Reset Game'));
    await tester.pumpAndSettle();

    expect(controller.isNumberMarkedOnAnyCard(7), isFalse);
    expect(controller.hasRoundProgress, isFalse);
    expect(find.text('Game reset — marks cleared'), findsOneWidget);
  });

  testWidgets('win pattern picker selects one pattern at a time', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await controller.loadState();

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Select win pattern'));
    await tester.pumpAndSettle();
    expect(find.text('Select Win Pattern'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('pattern-preview-horizontalAny')),
      findsOneWidget,
    );

    await tester.tap(find.text('Horizontal - Any'));
    await tester.pumpAndSettle();
    expect(controller.selectedMode, GameMode.horizontalAny);
    expect(find.text('Horizontal - Any'), findsOneWidget);
    expect(find.text('Apply'), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('pattern-preview-horizontalAny')),
      findsOneWidget,
    );

    await tester.tap(find.text('Horizontal - Any'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vertical - Any'));
    await tester.pumpAndSettle();
    expect(controller.selectedMode, GameMode.verticalAny);
    expect(find.text('Vertical - Any'), findsOneWidget);

    await tester.tap(find.text('Vertical - Any'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No game'));
    await tester.pumpAndSettle();
    expect(controller.selectedMode, isNull);
    expect(find.text('No game pattern'), findsOneWidget);
  });

  testWidgets('cartela count pill lives in the pinned session bar', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await controller.loadState();
    await controller.addCartelas(<int>[20000, 2]);

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('app-logo')), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(find.text('Add Cards'), findsOneWidget);
    final Finder badge = find.byKey(
      const ValueKey<String>('cartela-count-badge'),
    );
    expect(badge, findsOneWidget);
    expect(
      find.descendant(of: find.byType(AppBar), matching: badge),
      findsNothing,
    );
    expect(
      find.descendant(of: find.byType(CustomScrollView), matching: badge),
      findsNothing,
    );
    expect(
      find.descendant(of: badge, matching: find.text('2')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: badge, matching: find.byIcon(Icons.style_rounded)),
      findsOneWidget,
    );
    expect(find.text('2 cartelas'), findsNothing);
    expect(find.text('Select win pattern'), findsOneWidget);
    expect(
      tester.getTopRight(badge).dx,
      lessThan(tester.getTopLeft(find.text('Select win pattern')).dx),
    );
  });

  testWidgets('session bar stays pinned while the board scrolls', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await controller.loadState();
    await controller.addCartelas(<int>[20000, 2, 3, 4]);

    tester.view.physicalSize = const Size(390, 480);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    final Finder patternPicker = find.text('Select win pattern');
    final double beforeY = tester.getTopLeft(patternPicker).dy;

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -180));
    await tester.pumpAndSettle();

    expect(patternPicker, findsOneWidget);
    expect(tester.getTopLeft(patternPicker).dy, closeTo(beforeY, 0.1));
    expect(
      find.byKey(const ValueKey<String>('cartela-count-badge')),
      findsOneWidget,
    );
  });

  testWidgets('sorting lives in the More sheet and defaults to closest', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await controller.loadState();

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    expect(controller.sortConditions, <SortCondition>{
      SortCondition.closestToGame,
    });

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Sort cartelas'), findsOneWidget);
    expect(find.text('Closest to Game'), findsOneWidget);

    await tester.tap(find.text('Sort cartelas'));
    await tester.pumpAndSettle();
    expect(find.text('Sorting Mode'), findsOneWidget);

    // Swap the default condition for cartela-number order.
    await tester.tap(find.text('GAME · Closest to Game'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CART · Cartela No'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(controller.sortConditions, <SortCondition>{SortCondition.cartelaNo});

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Cartela No'), findsOneWidget);
  });

  testWidgets('cartela cards switch to dark styling in dark mode', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await controller.loadState();
    await controller.addCartelas(<int>[2]);
    await controller.setThemeModeCode('light');

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    Color surfaceColor() {
      final Container surface = tester.widget<Container>(
        find.byKey(const ValueKey<String>('cartela-surface-2')),
      );
      return (surface.decoration! as BoxDecoration).color!;
    }

    final Color lightSurface = surfaceColor();
    expect(lightSurface, AppTheme.paperLight);

    await controller.setThemeModeCode('dark');
    await tester.pumpAndSettle();

    final Color darkSurface = surfaceColor();
    expect(darkSurface, AppTheme.paperDark);
    expect(darkSurface, isNot(lightSurface));
    expect(darkSurface.computeLuminance(), lessThan(0.1));
    expect(
      AppTheme.paperCell(Brightness.dark),
      isNot(AppTheme.paperCell(Brightness.light)),
    );
    expect(
      AppTheme.paperInk(Brightness.dark),
      isNot(AppTheme.paperInk(Brightness.light)),
    );

    final Text header = tester.widget<Text>(
      find.byKey(const ValueKey<String>('cartela-header-2')),
    );
    expect(header.style?.color, AppTheme.paperInkDark);
    expect(header.data, isNot(contains('#')));
    expect(header.data, anyOf('2', 'Cartela 2'));
  });

  testWidgets('more sheet groups actions and shows current preferences', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await controller.loadState();

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();

    expect(find.text('More options'), findsOneWidget);
    expect(find.text('GAME'), findsOneWidget);
    expect(find.text('APPEARANCE'), findsOneWidget);
    expect(find.text('DANGER ZONE'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Add bingo card(s)'), findsOneWidget);
    expect(find.text('Sort cartelas'), findsOneWidget);
    expect(find.text('Closest to Game'), findsOneWidget);
    expect(find.text('ABOUT'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey<String>('about-app-name')))
          .data,
      'Hareg Bingo',
    );
    expect(find.text('Version 1.0.0'), findsOneWidget);
    expect(find.text('Developed by CHURA LABS'), findsOneWidget);
    expect(
      find.text('Do you need an app or website for your business?'),
      findsOneWidget,
    );
    expect(find.text('@churalabsbot'), findsOneWidget);
    expect(find.text('Long-press a cartela to remove it.'), findsNothing);
  });

  testWidgets('about Telegram link opens the bot deep link', (
    WidgetTester tester,
  ) async {
    const MethodChannel channel = MethodChannel(
      'plugins.flutter.io/url_launcher',
    );
    final List<MethodCall> calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
          calls.add(call);
          return call.method == 'launch';
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    final BingoController controller = await buildController();
    await controller.loadState();
    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();

    final Finder telegramLink = find.byKey(
      const ValueKey<String>('about-telegram-link'),
    );
    await tester.ensureVisible(telegramLink);
    await tester.tap(telegramLink);
    await tester.pumpAndSettle();

    final MethodCall launch = calls.firstWhere(
      (MethodCall call) => call.method == 'launch',
    );
    final Map<String, Object?> args = Map<String, Object?>.from(
      launch.arguments as Map,
    );
    expect(args['url'], 'https://t.me/churalabsbot');
  });

  testWidgets('delete button on a cartela opens the remove confirmation', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await controller.loadState();
    await controller.addCartelas(<int>[20000]);

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsNothing);
    await tester.tap(find.byTooltip('Remove cartela 20000'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Card?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  });

  testWidgets('near-win header badge is removed while card shows distance', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await buildController();
    await controller.loadState();
    await controller.setGameMode(0); // Horizontal - Any
    await controller.addCartelas(<int>[20000]);

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    for (final String numLabel in <String>['7', '16', '31', '46']) {
      await tester.tap(find.text(numLabel).first);
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text('Near win: 1'), findsNothing);
    expect(find.text('1 to go'), findsOneWidget);
    expect(find.text('1 Winning'), findsNothing);
  });

  testWidgets(
    'win celebration vibrates, stays until tapped, and win badge reopens it',
    (WidgetTester tester) async {
      final List<MethodCall> platformCalls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async {
          platformCalls.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      final BingoController controller = await buildController();
      await controller.loadState();
      await controller.setGameMode(0); // Horizontal - Any
      await controller.addCartelas(<int>[20000]);

      await tester.pumpWidget(HaregBingoApp(controller: controller));
      await tester.pumpAndSettle();

      for (final String numLabel in <String>['7', '16', '31', '46', '61']) {
        await tester.tap(find.text(numLabel).first);
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(find.text('1 Winning'), findsOneWidget);
      expect(find.text('BINGO!'), findsOneWidget);
      expect(
        platformCalls.any(
          (MethodCall call) =>
              call.method == 'HapticFeedback.vibrate' && call.arguments == null,
        ),
        isTrue,
      );

      // The celebration animation has finished but the dialog must remain.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('BINGO!'), findsOneWidget);

      await tester.tap(find.text('BINGO!'));
      await tester.pumpAndSettle();
      expect(find.text('BINGO!'), findsNothing);

      await tester.tap(find.text('1 Winning'));
      await tester.pumpAndSettle();
      expect(find.text('BINGO!'), findsOneWidget);
    },
  );
}
