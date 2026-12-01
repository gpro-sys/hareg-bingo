import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareg_bingo/controllers/bingo_controller.dart';
import 'package:hareg_bingo/main.dart';
import 'package:hareg_bingo/models/bingo_call.dart';
import 'package:hareg_bingo/models/bingo_card.dart';
import 'package:hareg_bingo/services/card_storage.dart';
import 'package:hareg_bingo/widgets/ball_widget.dart';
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
    return BingoController(
      libraryLoader: () async => sampleLibrary,
      drawerFactory: () => BingoDrawer.standard(seed: 7),
    );
  }

  testWidgets('starts in player mode with empty onboarding and no caller dock',
      (WidgetTester tester) async {
    final BingoController controller = buildController();
    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Select Your Cartelas'), findsOneWidget);
    expect(find.text('Add Cards'), findsOneWidget);
    expect(find.text('Mark #'), findsOneWidget);
    expect(find.text('New Round'), findsOneWidget);
    expect(find.text('Call'), findsNothing);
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
  });

  testWidgets('tapping a number on one card marks it across all matching cards',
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
  });

  testWidgets('caller mode toggle preserves recent balls and undo history',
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

    await tester.tap(find.byTooltip('Enable Caller Mode'));
    await tester.pumpAndSettle();

    expect(find.text('Call'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Call'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Call'));
    await tester.pumpAndSettle();

    expect(find.text('Called 2 / 75'), findsOneWidget);
    // 1 current ball + 2 recent ball chips = 3 BingoBallWidgets.
    expect(find.byType(BingoBallWidget), findsNWidgets(3));

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(find.text('Called 1 / 75'), findsOneWidget);
    expect(find.byType(BingoBallWidget), findsNWidgets(2));
    expect(find.byType(BingoBallPlaceholder), findsNothing);
  });

  testWidgets('quick mark 1-75 sheet updates all matching cards without overflow on 360px screen',
      (WidgetTester tester) async {
    final BingoController controller = buildController();
    await controller.loadState();
    await controller.addCartelas(<int>[20000, 2]);

    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 640),
          textScaler: TextScaler.linear(1.25),
        ),
        child: HaregBingoApp(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mark #'));
    await tester.pumpAndSettle();

    expect(find.text('Quick Mark (1–75)'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilterChip, '7'));
    await tester.pumpAndSettle();

    expect(controller.marksFor(20000), contains(0));
    expect(controller.marksFor(2), contains(5));
  });

  testWidgets('renders cleanly in dark mode with win highlight and zero overflow',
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
  });
}
