import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareg_bingo/controllers/bingo_controller.dart';
import 'package:hareg_bingo/logic/game_engine.dart';
import 'package:hareg_bingo/main.dart';
import 'package:hareg_bingo/models/bingo_card.dart';
import 'package:hareg_bingo/services/card_storage.dart';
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

  BingoController buildController() {
    return BingoController(libraryLoader: () async => sampleLibrary);
  }

  Finder numberBalls() => find.byWidgetPredicate((Widget widget) {
    final Key? key = widget.key;
    return key is ValueKey<String> && key.value.startsWith('number-ball-');
  });

  testWidgets('starts with empty onboarding and BINGO letter dock', (
    WidgetTester tester,
  ) async {
    final BingoController controller = buildController();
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

  testWidgets(
    'responsive grid places 2 cards side-by-side on phone and 4 on wide screen',
    (WidgetTester tester) async {
      final BingoController controller = buildController();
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
      final BingoController controller = buildController();
      await controller.loadState();
      await controller.addCartelas(<int>[20000, 2]);

      tester.view.physicalSize = const Size(412, 892);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(HaregBingoApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('0/24'), findsNWidgets(2));

      // Number 7 appears on both Card #20000 and Card #2.
      await tester.tap(find.text('7').first);
      await tester.pumpAndSettle();

      expect(find.text('1/24'), findsNWidgets(2));
      expect(controller.marksFor(20000), contains(0));
      expect(controller.marksFor(2), contains(5));

      // Tapping 7 on the second card unmarks both.
      await tester.tap(find.text('7').last);
      await tester.pumpAndSettle();

      expect(find.text('0/24'), findsNWidgets(2));
    },
  );

  testWidgets(
    'renders cleanly in dark mode with win highlight and zero overflow',
    (WidgetTester tester) async {
      final BingoController controller = buildController();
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

  testWidgets('Quick Mark toggles a number across all active cartelas', (
    WidgetTester tester,
  ) async {
    final BingoController controller = buildController();
    await controller.loadState();
    await controller.addCartelas(<int>[20000, 2]);

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    // Both sample cards contain the number 7 in the B column.
    await tester.tap(find.byKey(const ValueKey<String>('letter-mark-B')));
    await tester.pumpAndSettle();
    expect(find.text('B Numbers'), findsOneWidget);
    expect(numberBalls(), findsNWidgets(15));
    expect(find.byKey(const ValueKey<String>('number-ball-16')), findsNothing);

    final Finder sevenChip = find.byKey(
      const ValueKey<String>('number-ball-7'),
    );
    expect(sevenChip, findsOneWidget);

    await tester.tap(sevenChip);
    await tester.pumpAndSettle();

    expect(controller.isNumberMarkedOnAnyCard(7), isTrue);
    expect(controller.marksFor(20000), contains(0));
    expect(controller.marksFor(2), contains(5));

    await tester.tap(sevenChip);
    await tester.pumpAndSettle();

    expect(controller.isNumberMarkedOnAnyCard(7), isFalse);
    expect(controller.marksFor(20000), isNot(contains(0)));
    expect(controller.marksFor(2), isNot(contains(5)));
  });

  testWidgets('each BINGO letter opens only its own number range', (
    WidgetTester tester,
  ) async {
    final BingoController controller = buildController();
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
    final BingoController controller = buildController();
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
    final BingoController controller = buildController();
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
    final BingoController controller = buildController();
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

  testWidgets('win pattern picker selects multiple patterns', (
    WidgetTester tester,
  ) async {
    final BingoController controller = buildController();
    await controller.loadState();

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Select win pattern'));
    await tester.pumpAndSettle();
    expect(find.text('Select Win Patterns'), findsOneWidget);

    await tester.tap(find.text('Horizontal - Any'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vertical - Any'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(controller.selectedModes, <GameMode>[
      GameMode.horizontalAny,
      GameMode.verticalAny,
    ]);
    expect(find.text('2 Win Patterns'), findsOneWidget);
  });

  testWidgets('app bar promotes Add Cards and session bar shows count', (
    WidgetTester tester,
  ) async {
    final BingoController controller = buildController();
    await controller.loadState();
    await controller.addCartelas(<int>[20000, 2]);

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Add Cards'), findsOneWidget);
    expect(find.text('2 cartelas'), findsOneWidget);
    expect(find.text('Sort'), findsOneWidget);
    expect(find.text('Select win pattern'), findsOneWidget);
  });

  testWidgets('sort chip opens the picker and can be cleared', (
    WidgetTester tester,
  ) async {
    final BingoController controller = buildController();
    await controller.loadState();

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    expect(find.text('Sorting Mode'), findsOneWidget);

    await tester.tap(find.textContaining('Cartela No'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(controller.sortConditions, <SortCondition>{SortCondition.cartelaNo});
    expect(find.text('Sort: Cartela No'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear sort'));
    await tester.pumpAndSettle();

    expect(controller.sortConditions, isEmpty);
    expect(find.text('Sort'), findsOneWidget);
  });

  testWidgets('more sheet groups actions and shows current preferences', (
    WidgetTester tester,
  ) async {
    final BingoController controller = buildController();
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
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Add bingo card(s)'), findsOneWidget);
  });

  testWidgets('long-press a cartela opens the remove confirmation', (
    WidgetTester tester,
  ) async {
    final BingoController controller = buildController();
    await controller.loadState();
    await controller.addCartelas(<int>[20000]);

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.longPress(find.byType(BingoCardWidget).first);
    await tester.pumpAndSettle();

    expect(find.text('Delete Card?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  });

  testWidgets('near-win count appears until the cartela wins', (
    WidgetTester tester,
  ) async {
    final BingoController controller = buildController();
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

    expect(find.text('Near win: 1'), findsOneWidget);
    expect(find.text('1 Winning'), findsNothing);
  });

  testWidgets('win badge reopens the celebration', (WidgetTester tester) async {
    final BingoController controller = buildController();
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

    await tester.tap(find.text('1 Winning'));
    await tester.pump();

    expect(find.text('BINGO!'), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
