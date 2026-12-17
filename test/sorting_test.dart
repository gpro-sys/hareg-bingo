import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareg_bingo/controllers/bingo_controller.dart';
import 'package:hareg_bingo/logic/game_engine.dart';
import 'package:hareg_bingo/main.dart';
import 'package:hareg_bingo/models/bingo_card.dart';
import 'package:hareg_bingo/services/card_storage.dart';
import 'package:hareg_bingo/widgets/bingo_card_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Builds a card whose numbers are disjoint from cards in other [group]s, so
/// marking a value affects exactly one card in these tests.
BingoCard _card(int cartelaNo, int group) {
  List<int> column(int start) => <int>[
    start,
    start + 1,
    start + 2,
    start + 3,
    start + 4,
  ];
  final List<int> b = column(1 + group * 5);
  final List<int> i = column(16 + group * 5);
  final List<int> n = column(31 + group * 5);
  final List<int> g = column(46 + group * 5);
  final List<int> o = column(61 + group * 5);
  return BingoCard(
    id: cartelaNo,
    cartelaNo: cartelaNo,
    numbers: <int>[
      b[0], i[0], n[0], g[0], o[0], //
      b[1], i[1], n[1], g[1], o[1], //
      b[2], i[2], 0, g[2], o[2], //
      b[3], i[3], n[3], g[3], o[3], //
      b[4], i[4], n[4], g[4], o[4], //
    ],
  );
}

void main() {
  late List<BingoCard> library;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await CardStorage.setup();
    library = <BingoCard>[_card(1, 0), _card(2, 1), _card(3, 2)];
  });

  Future<BingoController> readyController() async {
    final BingoController controller = BingoController(
      libraryLoader: () async => library,
    );
    await controller.loadState();
    await controller.addCartelas(<int>[1, 2, 3]);
    return controller;
  }

  List<int> order(BingoController controller) {
    return controller.cards.map((BingoCard c) => c.cartelaNo).toList();
  }

  void markAll(BingoController controller, List<int> values) {
    for (final int value in values) {
      controller.toggleNumberAcrossAllCards(value);
    }
  }

  test('Closest to Game ranks by fewest marks to a winning line', () async {
    final BingoController controller = await readyController();
    await controller.setGameMode(GameMode.horizontalAny.index);
    await controller.applySortConditions(<SortCondition>{
      SortCondition.closestToGame,
    });

    // Every card needs 4 marks (the free-centre row has 4 non-free cells).
    expect(order(controller), <int>[1, 2, 3]);

    // Cartela 3: four of five cells in its top row -> one mark from winning.
    markAll(controller, <int>[11, 26, 41, 56]);
    expect(controller.distanceToGame(library[2]), 1);
    expect(
      order(controller),
      <int>[3, 1, 2],
      reason: 'Closest-to-game cartela must move to the first slot',
    );

    // Cartela 1 also reaches one away -> tie broken by cartela number.
    markAll(controller, <int>[1, 16, 31, 46]);
    expect(controller.distanceToGame(library[0]), 1);
    expect(order(controller), <int>[1, 3, 2]);

    // Completing cartela 1's row makes it the clear leader (distance 0).
    markAll(controller, <int>[61]);
    expect(controller.distanceToGame(library[0]), 0);
    expect(order(controller).first, 1);
  });

  test(
    'Closest to Game re-ranks when the selected game mode changes',
    () async {
      final BingoController controller = await readyController();
      await controller.setGameMode(GameMode.horizontalAny.index);
      await controller.applySortConditions(<SortCondition>{
        SortCondition.closestToGame,
      });

      // Cartela 3 is one away horizontally (top row).
      markAll(controller, <int>[11, 26, 41, 56]);
      // Cartela 1 is one away vertically (first column), not horizontally.
      markAll(controller, <int>[1, 2, 3, 4]);
      expect(order(controller), <int>[3, 1, 2]);

      // Switching to vertical makes cartela 1 the closest.
      await controller.setGameMode(GameMode.verticalAny.index);
      expect(order(controller), <int>[1, 3, 2]);
      expect(controller.distanceToGame(library[0]), 1);
      expect(controller.distanceToGame(library[2]), 3);
    },
  );

  test(
    'Closest to Game falls back to most marked with no game selected',
    () async {
      final BingoController controller = await readyController();
      await controller.applySortConditions(<SortCondition>{
        SortCondition.closestToGame,
      });

      markAll(controller, <int>[11, 12, 13]);
      expect(controller.markedCount(library[2]), 3);
      expect(order(controller), <int>[3, 1, 2]);
    },
  );

  test('Closest to Game is active by default', () async {
    final BingoController controller = await readyController();
    await controller.setGameMode(GameMode.horizontalAny.index);

    expect(controller.sortConditions, <SortCondition>{
      SortCondition.closestToGame,
    });

    // Cartela 3 reaches the top row first and must lead without any setup.
    markAll(controller, <int>[11, 26, 41, 56]);
    expect(order(controller), <int>[3, 1, 2]);
  });

  test('An empty sort selection falls back to Closest to Game', () async {
    final BingoController controller = await readyController();
    await controller.applySortConditions(<SortCondition>{});

    expect(controller.sortConditions, <SortCondition>{
      SortCondition.closestToGame,
    });
  });

  test('Least Marked still ranks by total marks', () async {
    final BingoController controller = await readyController();
    await controller.applySortConditions(<SortCondition>{
      SortCondition.leastMarked,
    });

    markAll(controller, <int>[1, 16]);
    expect(order(controller), <int>[2, 3, 1]);
  });

  test('New Round re-applies the active game sort', () async {
    final BingoController controller = await readyController();
    await controller.setGameMode(GameMode.horizontalAny.index);
    await controller.applySortConditions(<SortCondition>{
      SortCondition.closestToGame,
    });
    markAll(controller, <int>[11, 26, 41, 56]);
    expect(order(controller), <int>[3, 1, 2]);

    await controller.resetRound();
    expect(order(controller), <int>[1, 2, 3]);
  });

  testWidgets('Grid shows the closest cartela first and reorders live', (
    WidgetTester tester,
  ) async {
    final BingoController controller = await readyController();
    await controller.setGameMode(GameMode.horizontalAny.index);
    await controller.applySortConditions(<SortCondition>{
      SortCondition.closestToGame,
    });

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(HaregBingoApp(controller: controller));
    await tester.pumpAndSettle();

    List<int> uiOrder() {
      return tester
          .widgetList<BingoCardWidget>(find.byType(BingoCardWidget))
          .map((BingoCardWidget w) => w.card.cartelaNo)
          .toList();
    }

    expect(uiOrder(), <int>[1, 2, 3]);

    markAll(controller, <int>[11, 26, 41, 56]);
    await tester.pumpAndSettle();

    expect(
      uiOrder(),
      <int>[3, 1, 2],
      reason: 'The rendered grid must reflect the live closest-to-game sort',
    );
  });
}
