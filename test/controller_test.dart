import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareg_bingo/controllers/bingo_controller.dart';
import 'package:hareg_bingo/logic/game_engine.dart';
import 'package:hareg_bingo/models/bingo_card.dart';
import 'package:hareg_bingo/services/card_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

BingoCard _sampleCard(int cartelaNo, {List<int>? bCol}) {
  final List<int> b = bCol ?? <int>[1, 2, 3, 4, 5];
  return BingoCard(
    id: cartelaNo,
    cartelaNo: cartelaNo,
    numbers: <int>[
      b[0], 16, 31, 46, 61, // row 0
      b[1], 17, 32, 47, 62, // row 1
      b[2], 18, 0, 48, 63, // row 2 (12 == FREE)
      b[3], 19, 33, 49, 64, // row 3
      b[4], 20, 34, 50, 65, // row 4
    ],
  );
}

void main() {
  group('BingoController', () {
    late List<BingoCard> library;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await CardStorage.setup();
      library = <BingoCard>[
        _sampleCard(1, bCol: <int>[7, 8, 9, 10, 11]),
        _sampleCard(2, bCol: <int>[12, 7, 13, 14, 15]),
        _sampleCard(3, bCol: <int>[1, 2, 3, 4, 5]),
      ];
    });

    test(
      'toggleCell marks and unmarks matching numbers across all active cards',
      () async {
        final BingoController controller = BingoController(
          libraryLoader: () async => library,
        );
        await controller.loadState();

        final AddCardsResult addResult = await controller.addCartelas(<int>[
          1,
          2,
          3,
        ]);
        expect(addResult.addedCount, 3);
        expect(addResult.alreadyActiveCount, 0);

        // Number 7 is at index 0 on card 1 and index 5 on card 2, absent on card 3.
        final ToggleNumberResult? firstTap = controller.toggleCell(
          library[0],
          0,
        );
        expect(firstTap, isNotNull);
        expect(firstTap!.isMarked, isTrue);
        expect(firstTap.affectedCards, 2);
        expect(controller.marksFor(1), containsAll(<int>[0, 12]));
        expect(controller.marksFor(2), containsAll(<int>[5, 12]));
        expect(controller.marksFor(3), <int>{12});

        // Tapping index 5 on card 2 unmarks 7 across both cards.
        final ToggleNumberResult? secondTap = controller.toggleCell(
          library[1],
          5,
        );
        expect(secondTap!.isMarked, isFalse);
        expect(controller.marksFor(1), <int>{12});
        expect(controller.marksFor(2), <int>{12});
      },
    );

    test(
      'cross-card marking triggers win announcements for affected cards',
      () async {
        final BingoController controller = BingoController(
          libraryLoader: () async => library,
        );
        await controller.loadState();
        await controller.setGameMode(GameMode.horizontalAny.index);
        await controller.addCartelas(<int>[1, 2]);

        // Row 0 on card 1 is [7, 16, 31, 46, 61].
        // Row 0 on card 2 is [12, 16, 31, 46, 61].
        controller.toggleCell(
          library[0],
          0,
        ); // 7 (card 1 col 0, card 2 col 0 row 1)
        controller.toggleCell(library[0], 1); // 16 (shared)
        controller.toggleCell(library[0], 2); // 31 (shared)
        controller.toggleCell(library[0], 3); // 46 (shared)
        final ToggleNumberResult? winTap = controller.toggleCell(
          library[0],
          4,
        ); // 61 completes row 0 on card 1

        expect(winTap!.newWins, hasLength(1));
        expect(winTap.newWins.first.card.cartelaNo, 1);
        expect(controller.winningCardsCount, 1);
        expect(controller.winningCellsFor(1), <int>[0, 1, 2, 3, 4]);

        // Now tapping 12 on card 2 completes row 0 on card 2 as well.
        final ToggleNumberResult? card2Win = controller.toggleCell(
          library[1],
          0,
        );
        expect(card2Win!.newWins, hasLength(1));
        expect(card2Win.newWins.first.card.cartelaNo, 2);
        expect(controller.winningCardsCount, 2);
      },
    );

    test(
      'addCartelas handles duplicates and out-of-range persisted game mode',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          CardStorage.kSelectedGameMode: 999,
        });
        await CardStorage.setup();

        final BingoController controller = BingoController(
          libraryLoader: () async => library,
        );
        await controller.loadState();
        expect(controller.selectedModeIndex, CardStorage.noGameModeIndex);
        expect(controller.selectedMode, isNull);
        expect(controller.markingColor, const Color(0xFFFF9800));

        final AddCardsResult first = await controller.addCartelas(<int>[1, 2]);
        expect(first.addedCount, 2);
        final AddCardsResult second = await controller.addCartelas(<int>[
          2,
          3,
          9999,
        ]);
        expect(second.addedCount, 1);
        expect(second.alreadyActiveCount, 1);
        expect(second.alreadyActiveCartelaNumbers, <int>[2]);
        expect(second.firstInvalidCartela, 9999);
      },
    );

    test('resetRound clears marks and win state', () async {
      final BingoController controller = BingoController(
        libraryLoader: () async => library,
      );
      await controller.loadState();
      await controller.setGameMode(GameMode.horizontalAny.index);
      await controller.addCartelas(<int>[1, 2]);

      controller.toggleCell(library[0], 0);
      controller.toggleCell(library[0], 1);
      controller.toggleCell(library[0], 2);
      controller.toggleCell(library[0], 3);
      controller.toggleCell(library[0], 4);

      expect(controller.markedCount(library[0]), 5);
      expect(controller.winningCardsCount, 1);

      await controller.resetRound();

      expect(controller.markedCount(library[0]), 0);
      expect(controller.winningCardsCount, 0);
      expect(controller.hasRoundProgress, isFalse);
      expect(controller.lastCalledNumbers, isEmpty);
    });

    test(
      'lastCalledNumbers keeps the three most recently marked values',
      () async {
        final BingoController controller = BingoController(
          libraryLoader: () async => library,
        );
        await controller.loadState();
        await controller.addCartelas(<int>[1, 2]);

        controller.toggleNumberAcrossAllCards(7);
        controller.toggleNumberAcrossAllCards(16);
        controller.toggleNumberAcrossAllCards(31);
        expect(controller.lastCalledNumbers, <int>[31, 16, 7]);

        controller.toggleNumberAcrossAllCards(46);
        expect(controller.lastCalledNumbers, <int>[46, 31, 16]);

        // Unmarking removes the value; remarking moves it to the front.
        controller.toggleNumberAcrossAllCards(31);
        expect(controller.lastCalledNumbers, <int>[46, 16]);
        controller.toggleNumberAcrossAllCards(31);
        expect(controller.lastCalledNumbers, <int>[31, 46, 16]);
      },
    );

    test(
      'deleting a card drops last-called numbers no longer marked anywhere',
      () async {
        final BingoController controller = BingoController(
          libraryLoader: () async => library,
        );
        await controller.loadState();
        await controller.addCartelas(<int>[1, 2]);

        controller.toggleNumberAcrossAllCards(12); // only on card 2
        controller.toggleNumberAcrossAllCards(7); // on both cards
        controller.toggleNumberAcrossAllCards(16); // on both cards
        expect(controller.lastCalledNumbers, <int>[16, 7, 12]);

        await controller.deleteCard(library[1]);
        expect(controller.lastCalledNumbers, <int>[16, 7]);

        await controller.deleteAllCards();
        expect(controller.lastCalledNumbers, isEmpty);
      },
    );

    test(
      'lastCalledNumbers restores only values still marked and caps at three',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          CardStorage.kCardMarks: '{"1":[12,1,2,3,4]}',
          CardStorage.kLastCalledNumbers: '[99, 61, 61, 31, 16, 4]',
        });
        await CardStorage.setup();
        await CardStorage.saveActiveCards(<BingoCard>[library[0]]);

        final BingoController restored = BingoController(
          libraryLoader: () async => library,
        );
        await restored.loadState();

        expect(restored.lastCalledNumbers, <int>[61, 31, 16]);
      },
    );

    test('selecting a new win pattern replaces the previous one', () async {
      final BingoController controller = BingoController(
        libraryLoader: () async => library,
      );
      await controller.loadState();
      await controller.setGameMode(GameMode.horizontalAny.index);
      await controller.addCartelas(<int>[1]);

      for (final int index in <int>[0, 1, 2, 3, 4]) {
        controller.toggleCell(library[0], index);
      }
      expect(controller.winningCardsCount, 1);

      await controller.setGameMode(GameMode.verticalAny.index);
      expect(controller.selectedMode, GameMode.verticalAny);
      expect(controller.winningCardsCount, 0);

      for (final int index in <int>[5, 10, 15, 20]) {
        controller.toggleCell(library[0], index);
      }
      expect(controller.winningCardsCount, 1);
    });

    test(
      'selected win pattern persists and migrates from the multi-pattern key',
      () async {
        final BingoController controller = BingoController(
          libraryLoader: () async => library,
        );
        await controller.loadState();
        await controller.setGameMode(GameMode.fourCorners.index);

        final BingoController restored = BingoController(
          libraryLoader: () async => library,
        );
        await restored.loadState();
        expect(restored.selectedModeIndex, GameMode.fourCorners.index);
        expect(restored.selectedMode, GameMode.fourCorners);

        SharedPreferences.setMockInitialValues(<String, Object>{
          CardStorage.kSelectedGameModes: <String>[
            '${GameMode.horizontalAny.index}',
            '${GameMode.fourCorners.index}',
          ],
        });
        await CardStorage.setup();
        final BingoController migrated = BingoController(
          libraryLoader: () async => library,
        );
        await migrated.loadState();
        expect(migrated.selectedModeIndex, GameMode.horizontalAny.index);

        SharedPreferences.setMockInitialValues(<String, Object>{
          CardStorage.kSelectedGameMode: GameMode.diagonal.index,
        });
        await CardStorage.setup();
        final BingoController legacy = BingoController(
          libraryLoader: () async => library,
        );
        await legacy.loadState();
        expect(legacy.selectedModeIndex, GameMode.diagonal.index);
      },
    );
  });
}
