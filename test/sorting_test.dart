import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareg_bingo/controllers/bingo_controller.dart';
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
  late List<BingoCard> library;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await CardStorage.setup();
    // B columns are disjoint so marks can target a single card:
    // card 1 -> 1..5, card 2 -> 6..10, card 3 -> 11..15.
    library = <BingoCard>[
      _card(1, <int>[1, 2, 3, 4, 5]),
      _card(2, <int>[6, 7, 8, 9, 10]),
      _card(3, <int>[11, 12, 13, 14, 15]),
    ];
  });

  Future<BingoController> readyController() async {
    final BingoController controller =
        BingoController(libraryLoader: () async => library);
    await controller.loadState();
    await controller.addCartelas(<int>[1, 2, 3]);
    return controller;
  }

  List<int> order(BingoController controller) {
    return controller.cards.map((BingoCard c) => c.cartelaNo).toList();
  }

  test('Most Marked re-sorts live while marks change', () async {
    final BingoController controller = await readyController();
    await controller.applySortConditions(<SortCondition>{
      SortCondition.mostMarked,
    });

    // No marks yet: tie broken by cartela number.
    expect(order(controller), <int>[1, 2, 3]);

    // Mark three numbers unique to cartela 3.
    controller.toggleNumberAcrossAllCards(11);
    controller.toggleNumberAcrossAllCards(12);
    controller.toggleNumberAcrossAllCards(13);

    expect(controller.markedCount(library[2]), 3);
    expect(order(controller), <int>[3, 1, 2],
        reason: 'Most-marked cartela must move to the first slot immediately');

    // Unmark one still leaves cartela 3 ahead.
    controller.toggleNumberAcrossAllCards(13);
    expect(order(controller), <int>[3, 1, 2]);

    // Unmarking everything returns to the tie-break order.
    controller.toggleNumberAcrossAllCards(11);
    controller.toggleNumberAcrossAllCards(12);
    expect(order(controller), <int>[1, 2, 3]);
  });

  test('Least Marked re-sorts live while marks change', () async {
    final BingoController controller = await readyController();
    await controller.applySortConditions(<SortCondition>{
      SortCondition.leastMarked,
    });

    controller.toggleNumberAcrossAllCards(1);
    controller.toggleNumberAcrossAllCards(2);

    expect(order(controller), <int>[2, 3, 1]);
  });

  test('New Round restores the tie-break order under a mark sort', () async {
    final BingoController controller = await readyController();
    await controller.applySortConditions(<SortCondition>{
      SortCondition.mostMarked,
    });
    controller.toggleNumberAcrossAllCards(11);
    expect(order(controller), <int>[3, 1, 2]);

    await controller.resetRound();
    expect(order(controller), <int>[1, 2, 3]);
  });

  testWidgets('Grid shows the most-marked cartela first and reorders live',
      (WidgetTester tester) async {
    final BingoController controller = await readyController();
    await controller.applySortConditions(<SortCondition>{
      SortCondition.mostMarked,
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

    controller.toggleNumberAcrossAllCards(11);
    controller.toggleNumberAcrossAllCards(12);
    controller.toggleNumberAcrossAllCards(13);
    await tester.pumpAndSettle();

    expect(uiOrder(), <int>[3, 1, 2],
        reason: 'The rendered grid must reflect the live mark sort');
  });
}
