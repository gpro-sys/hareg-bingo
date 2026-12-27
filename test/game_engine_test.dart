import 'package:flutter_test/flutter_test.dart';
import 'package:hareg_bingo/logic/game_engine.dart';
import 'package:hareg_bingo/models/bingo_ball.dart';
import 'package:hareg_bingo/models/bingo_call.dart';
import 'package:hareg_bingo/models/bingo_card.dart';

void main() {
  group('GameEngine pattern checks', () {
    List<bool> markedCells(Set<int> indexes) {
      final m = List<bool>.filled(25, false);
      m[12] = true; // free
      for (final i in indexes) {
        m[i] = true;
      }
      return m;
    }

    test('row win detection for each mode', () {
      expect(GamePatternChecks.rows[2], contains(BingoCard.freeCellIndex));
      expect(
        GameEngine.evaluate(
          GameMode.horizontalAny,
          marked: markedCells({0, 1, 3, 4}),
        ),
        isFalse,
      );
      expect(
        GameEngine.evaluate(
          GameMode.horizontalAny,
          marked: markedCells({0, 1, 4}),
        ),
        isFalse,
      );
      // Row 0 all plus free.
      expect(
        GameEngine.evaluate(
          GameMode.horizontalAny,
          marked: markedCells({0, 1, 2, 3, 4}),
        ),
        isTrue,
      );
      // Row 2 (the free row) complete already on a fresh card, so
      // Not Touching Free only looks at rows 0,1,3,4.
      expect(
        GameEngine.evaluate(
          GameMode.horizontalNotTouchingFree,
          marked: markedCells({}),
        ),
        isFalse,
      );
      expect(
        GameEngine.evaluate(
          GameMode.horizontalNotTouchingFree,
          marked: markedCells({15, 16, 17, 18, 19}),
        ),
        isTrue,
      );
      // Vertical: column 2 contains the free slot.
      expect(
        GameEngine.evaluate(
          GameMode.verticalNotTouchingFree,
          marked: markedCells({0, 5, 10, 15, 20}),
        ),
        isTrue,
      );
      // Column 2 completes only when its four live numbers join the free cell.
      expect(
        GameEngine.evaluate(
          GameMode.verticalTouchingFree,
          marked: markedCells({2, 7, 17, 22}),
        ),
        isTrue,
      );
      expect(
        GameEngine.evaluate(
          GameMode.verticalTouchingFree,
          marked: markedCells({}),
        ),
        isFalse,
      );
    });

    test('squares and rectangles', () {
      // 2x2 block anchored top-left: cells 0,1,5,6.
      expect(
        GameEngine.evaluate(
          GameMode.squaresAny,
          marked: markedCells({0, 1, 5, 6}),
        ),
        isTrue,
      );
      expect(
        GameEngine.evaluate(
          GameMode.squaresNotTouchingFree,
          marked: markedCells({0, 1, 5, 6}),
        ),
        isTrue,
      );
      expect(
        GameEngine.evaluate(
          GameMode.squaresTouchingFree,
          marked: markedCells({0, 1, 5, 6}),
        ),
        isFalse,
      );
      // Block (1,1)-(2,2) touches free: indexes 6,7,11,12(free).
      expect(
        GameEngine.evaluate(
          GameMode.squaresTouchingFree,
          marked: markedCells({6, 7, 11}),
        ),
        isTrue,
      );
      // Rectangles: 2x3 anchored at (0,1) => indexes 1,2,3,6,7,8 (contains free 12? no)
      expect(
        GameEngine.evaluate(
          GameMode.rectanglesAny,
          marked: markedCells({1, 2, 3, 6, 7, 8}),
        ),
        isTrue,
      );
      expect(
        GameEngine.evaluate(
          GameMode.rectanglesNotTouchingFree,
          marked: markedCells({1, 2, 3, 6, 7, 8}),
        ),
        isTrue,
      );
      expect(
        GameEngine.evaluate(
          GameMode.rectanglesTouchingFree,
          marked: markedCells({1, 2, 3, 6, 7, 8}),
        ),
        isFalse,
      );
      // 2x3 anchored (2,0) -> rows 2..3, cols 0..2 -> indexes 10,11,12,15,16,17 -> touches free.
      expect(
        GameEngine.evaluate(
          GameMode.rectanglesTouchingFree,
          marked: markedCells({10, 11, 15, 16, 17}),
        ),
        isTrue,
      );
    });

    test('diagonal, corners, full house', () {
      // Dingbats diagonal (r == c) completes only with free centre filled:
      // cells {0,6,12,18,24}. Free is marked so index 6,0,18,24 needed.
      expect(
        GameEngine.evaluate(
          GameMode.diagonal,
          marked: markedCells({0, 6, 18, 24}),
        ),
        isTrue,
      );
      expect(
        GameEngine.evaluate(
          GameMode.fourCorners,
          marked: markedCells({0, 4, 20, 24}),
        ),
        isTrue,
      );
      expect(
        GameEngine.evaluate(
          GameMode.fourCorners,
          marked: markedCells({0, 4, 20}),
        ),
        isFalse,
      );
      final all = List<bool>.filled(25, true);
      expect(GameEngine.evaluate(GameMode.fullHouse, marked: all), isTrue);
      final allButOne = List<bool>.of(all)..[0] = false;
      expect(GameEngine.evaluate(GameMode.fullHouse, marked: allButOne), isFalse);
    });

    test('winningCells returns marked indexes used by highlight', () {
      final result = GameEngine.check(
        GameMode.horizontalAny,
        marked: markedCells({0, 1, 2, 3, 4}),
      );
      expect(result.hasWin, isTrue);
      expect(result.winningCells, containsAll(const <int>[0, 1, 2, 3, 4]));
      expect(result.kindLabel, 'Horizontal - Any');
    });
  });

  group('Hbret exact patterns', () {
    List<bool> markedCells(Set<int> indexes) {
      final m = List<bool>.filled(25, false);
      m[12] = true; // free
      for (final int i in indexes) {
        m[i] = true;
      }
      return m;
    }

    List<bool> markedWithoutFree(Set<int> indexes) {
      final m = List<bool>.filled(25, false);
      for (final int i in indexes) {
        m[i] = true;
      }
      return m;
    }

    const Set<int> corners = <int>{0, 4, 20, 24};

    test('enum contains each win pattern once', () {
      expect(GameMode.values, hasLength(67));
      expect(GameMode.horizontalAny.index, 0);
      expect(GameMode.verticalAny.index, 3);
      expect(GameMode.squaresAny.index, 6);
      expect(GameMode.rectanglesAny.index, 9);
      expect(GameMode.diagonal.index, 12);
      expect(GameMode.fourCorners.index, 13);
      expect(GameMode.fullHouse.index, 14);
      expect(GameMode.halfHouse.index, 15);
      expect(GameMode.hAnd3x3Triangle.index, 61);
      expect(GameMode.oneHAndOneRectangle.index, 62);
      expect(GameMode.twoRectangles.index, 63);
      expect(GameMode.twoRectanglesAndTwoCorners.index, 64);
      expect(GameMode.twoRectanglesAndOneCorner.index, 65);
      expect(GameMode.oneHAndOneLine.index, 66);
      expect(GameMode.values.toSet(), hasLength(GameMode.values.length));

      expect(GameMode.oneHAndOneRectangle.label, 'One H + One Rectangle');
      expect(GameMode.twoRectangles.label, 'Two Rectangles');
      expect(
        GameMode.twoRectanglesAndTwoCorners.label,
        'Two Rectangles + Two Corners',
      );
      expect(
        GameMode.twoRectanglesAndOneCorner.label,
        'Two Rectangles + One Corner',
      );
      expect(GameMode.oneHAndOneLine.label, 'One H + One Line');
    });

    test('half house wins on exactly the 8 edge bands and big triangles', () {
      final List<Set<int>> shapes = <Set<int>>[
        // Top 3 rows.
        <int>{0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14},
        // Bottom 3 rows.
        <int>{10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24},
        // Left 3 columns.
        <int>{0, 1, 2, 5, 6, 7, 10, 11, 12, 15, 16, 17, 20, 21, 22},
        // Right 3 columns.
        <int>{2, 3, 4, 7, 8, 9, 12, 13, 14, 17, 18, 19, 22, 23, 24},
        // Upper-left big triangle.
        <int>{0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 12, 15, 16, 20},
        // Upper-right big triangle.
        <int>{0, 1, 2, 3, 4, 6, 7, 8, 9, 12, 13, 14, 18, 19, 24},
        // Lower-left big triangle.
        <int>{0, 5, 6, 10, 11, 12, 15, 16, 17, 18, 20, 21, 22, 23, 24},
        // Lower-right big triangle.
        <int>{4, 8, 9, 12, 13, 14, 16, 17, 18, 19, 20, 21, 22, 23, 24},
      ];
      for (final Set<int> shape in shapes) {
        final result = GameEngine.check(
          GameMode.halfHouse,
          marked: markedCells(shape),
        );
        expect(result.hasWin, isTrue, reason: '$shape');
        expect(result.winningCells.toSet(), shape, reason: '$shape');
      }

      // Middle three rows are not a Half House shape.
      expect(
        GameEngine.evaluate(
          GameMode.halfHouse,
          marked: markedCells(<int>{
            5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19,
          }),
        ),
        isFalse,
      );
      // Middle three columns are not a Half House shape.
      expect(
        GameEngine.evaluate(
          GameMode.halfHouse,
          marked: markedCells(<int>{
            1, 2, 3, 6, 7, 8, 11, 12, 13, 16, 17, 18, 21, 22, 23,
          }),
        ),
        isFalse,
      );
      // Missing two middle-row edge cells breaks all 8 shapes.
      final Set<int> blocked = GamePatternChecks.everyNonFreeCell
          .where((int cell) => cell != 10 && cell != 14)
          .toSet();
      expect(
        GameEngine.evaluate(GameMode.halfHouse, marked: markedCells(blocked)),
        isFalse,
      );
      expect(
        GameEngine.remainingToWin(
          GameMode.halfHouse,
          marked: markedCells(<int>{}),
        ),
        14,
      );
    });

    test('shape tables match decoded Hbret dimensions', () {
      expect(GamePatternChecks.isoTriangles, hasLength(12));
      expect(
        GamePatternChecks.isoTriangles.every((s) => s.length == 9),
        isTrue,
      );
      expect(GamePatternChecks.filledYShapes, hasLength(4));
      expect(
        GamePatternChecks.filledYShapes.every((s) => s.length == 11),
        isTrue,
      );
      expect(GamePatternChecks.bigRightAngleTriangleShapes, hasLength(4));
      expect(
        GamePatternChecks.bigRightAngleTriangleShapes.every(
          (s) => s.length == 15,
        ),
        isTrue,
      );
      expect(GamePatternChecks.bigYShapes, hasLength(4));
      expect(GamePatternChecks.bigYShapes.every((s) => s.length == 7), isTrue);
      expect(GamePatternChecks.bigLHuggingLShapes, hasLength(4));
      expect(
        GamePatternChecks.bigLHuggingLShapes.every((s) => s.length == 16),
        isTrue,
      );
      expect(GamePatternChecks.bigTShapes, hasLength(4));
      expect(GamePatternChecks.bigTShapes.every((s) => s.length == 9), isTrue);
      expect(GamePatternChecks.diagonalFromCenterShapes, hasLength(4));
      expect(
        GamePatternChecks.diagonalFromCenterShapes.every((s) => s.length == 13),
        isTrue,
      );
      expect(GamePatternChecks.bigLShapes, hasLength(4));
      expect(GamePatternChecks.bigLShapes.every((s) => s.length == 9), isTrue);

      expect(GamePatternChecks.squares, hasLength(16));
      expect(GamePatternChecks.rectangles, hasLength(24));
      expect(GamePatternChecks.rectangles3x4, hasLength(12));
      expect(
        GamePatternChecks.rectangles3x4.every((s) => s.length == 12),
        isTrue,
      );
      expect(GamePatternChecks.rectangles3x4.first, <int>[
        0,
        1,
        2,
        3,
        5,
        6,
        7,
        8,
        10,
        11,
        12,
        13,
      ]);
      expect(GamePatternChecks.rectangles3x4.last, <int>[
        7,
        8,
        9,
        12,
        13,
        14,
        17,
        18,
        19,
        22,
        23,
        24,
      ]);

      expect(GamePatternChecks.completedLines, hasLength(10));
      expect(GamePatternChecks.smallHShapes, hasLength(18));
      expect(
        GamePatternChecks.smallHShapes.every((s) => s.length == 7),
        isTrue,
      );
      expect(GamePatternChecks.plusShapes, hasLength(9));
      expect(GamePatternChecks.plusShapes.every((s) => s.length == 5), isTrue);
      expect(GamePatternChecks.xShapes, hasLength(9));
      expect(GamePatternChecks.xShapes.every((s) => s.length == 5), isTrue);
      expect(GamePatternChecks.tShapes, hasLength(36));
      expect(GamePatternChecks.tShapes.every((s) => s.length == 5), isTrue);
      expect(GamePatternChecks.rightAngleTriangles, hasLength(36));
      expect(
        GamePatternChecks.rightAngleTriangles.every((s) => s.length == 6),
        isTrue,
      );
      expect(GamePatternChecks.threeByThreeSquares, hasLength(9));
      expect(
        GamePatternChecks.threeByThreeSquares.every((s) => s.length == 9),
        isTrue,
      );
      expect(GamePatternChecks.fourByFourTriangles, hasLength(16));
      expect(
        GamePatternChecks.fourByFourTriangles.every((s) => s.length == 10),
        isTrue,
      );
      expect(GamePatternChecks.fourByFourTriangles.first, <int>[
        0,
        1,
        2,
        3,
        5,
        6,
        7,
        10,
        11,
        15,
      ]);
    });

    test('big plus, big X and big H exclude the free center', () {
      expect(GamePatternChecks.bigPlus, hasLength(8));
      expect(GamePatternChecks.bigX, hasLength(8));
      expect(GamePatternChecks.bigH, hasLength(12));
      for (final List<int> shape in <List<int>>[
        GamePatternChecks.bigPlus,
        GamePatternChecks.bigX,
        GamePatternChecks.bigH,
      ]) {
        expect(shape, isNot(contains(BingoCard.freeCellIndex)));
      }

      expect(
        GameEngine.evaluate(
          GameMode.bigPlus,
          marked: markedWithoutFree(GamePatternChecks.bigPlus.toSet()),
        ),
        isTrue,
      );
      expect(
        GameEngine.evaluate(
          GameMode.bigX,
          marked: markedWithoutFree(GamePatternChecks.bigX.toSet()),
        ),
        isTrue,
      );
      expect(
        GameEngine.evaluate(
          GameMode.bigH,
          marked: markedWithoutFree(GamePatternChecks.bigH.toSet()),
        ),
        isTrue,
      );

      final missingPlusCell = GamePatternChecks.bigPlus.toSet()..remove(2);
      expect(
        GameEngine.evaluate(
          GameMode.bigPlus,
          marked: markedCells(missingPlusCell),
        ),
        isFalse,
      );
      expect(
        GameEngine.remainingToWin(
          GameMode.bigPlus,
          marked: markedCells(missingPlusCell),
        ),
        1,
      );
    });

    test('3x3 border requires a full 3x3 block, not its perimeter', () {
      final topMiddle = GamePatternChecks.threeByThreeSquares[1].toSet();
      expect(topMiddle, <int>{1, 2, 3, 6, 7, 8, 11, 12, 13});
      expect(topMiddle.intersection(corners), isEmpty);

      expect(
        GameEngine.evaluate(
          GameMode.threeByThreeSquareBorder,
          marked: markedCells(topMiddle),
        ),
        isTrue,
      );
      final perimeter = topMiddle.difference(<int>{7});
      expect(perimeter, hasLength(8));
      expect(
        GameEngine.evaluate(
          GameMode.threeByThreeSquareBorder,
          marked: markedCells(perimeter),
        ),
        isFalse,
      );
      expect(
        GameEngine.remainingToWin(
          GameMode.threeByThreeSquareBorder,
          marked: markedCells(perimeter),
        ),
        1,
      );
    });

    test('3x3 block with three outside corners', () {
      final middleBlock = GamePatternChecks.threeByThreeSquares[1].toSet();
      final withThreeCorners = markedCells({...middleBlock, 0, 4, 20});
      expect(
        GameEngine.evaluate(
          GameMode.threeByThreeSquareAndThreeCorners,
          marked: withThreeCorners,
        ),
        isTrue,
      );

      final withTwoCorners = markedCells({...middleBlock, 0, 4});
      expect(
        GameEngine.evaluate(
          GameMode.threeByThreeSquareAndThreeCorners,
          marked: withTwoCorners,
        ),
        isFalse,
      );
      expect(
        GameEngine.remainingToWin(
          GameMode.threeByThreeSquareAndThreeCorners,
          marked: withTwoCorners,
        ),
        1,
      );
    });

    test('3x4 rectangles and 4x4 right-angle triangles', () {
      final rectangle = GamePatternChecks.rectangles3x4.first.toSet();
      expect(
        GameEngine.evaluate(
          GameMode.threeByFourRectangle,
          marked: markedCells(rectangle),
        ),
        isTrue,
      );
      final rectangleMinusOne = rectangle.difference(<int>{13});
      expect(
        GameEngine.evaluate(
          GameMode.threeByFourRectangle,
          marked: markedCells(rectangleMinusOne),
        ),
        isFalse,
      );
      expect(
        GameEngine.remainingToWin(
          GameMode.threeByFourRectangle,
          marked: markedCells(rectangleMinusOne),
        ),
        1,
      );

      final triangle = GamePatternChecks.fourByFourTriangles.first.toSet();
      expect(
        GameEngine.evaluate(
          GameMode.fourByFourRightAngleTriangle,
          marked: markedCells(triangle),
        ),
        isTrue,
      );
      final triangleMinusOne = triangle.difference(<int>{15});
      expect(
        GameEngine.evaluate(
          GameMode.fourByFourRightAngleTriangle,
          marked: markedCells(triangleMinusOne),
        ),
        isFalse,
      );
      expect(
        GameEngine.remainingToWin(
          GameMode.fourByFourRightAngleTriangle,
          marked: markedCells(triangleMinusOne),
        ),
        1,
      );
    });

    test('two X / plus / T / H shapes require non-overlapping pairs', () {
      // Disjoint small X pair (centers 7 and 16).
      expect(
        GameEngine.evaluate(
          GameMode.twoXsOverlapping,
          marked: markedCells({1, 3, 7, 10, 11, 12, 13, 16, 20, 22}),
        ),
        isTrue,
      );
      // Two overlapping small Xs (centers 7 and 13) do not form a pair.
      expect(
        GameEngine.evaluate(
          GameMode.twoXsOverlapping,
          marked: markedCells({1, 3, 7, 9, 11, 13, 17, 19}),
        ),
        isFalse,
      );

      // Disjoint pluses at centers 6 and 18.
      expect(
        GameEngine.evaluate(
          GameMode.twoPlusNoOverlap,
          marked: markedCells({1, 5, 6, 7, 11, 13, 17, 18, 19, 23}),
        ),
        isTrue,
      );
      // Overlapping pluses at centers 6 and 7 do not form a pair.
      expect(
        GameEngine.evaluate(
          GameMode.twoPlusNoOverlap,
          marked: markedCells({1, 2, 5, 6, 7, 8, 11, 12}),
        ),
        isFalse,
      );

      // Disjoint T shapes [0,1,2,6,11] and [12,13,14,18,23].
      expect(
        GameEngine.evaluate(
          GameMode.twoTsNoOverlap,
          marked: markedCells({0, 1, 2, 6, 11, 12, 13, 14, 18, 23}),
        ),
        isTrue,
      );
      // Overlapping T shapes at the top-left only.
      expect(
        GameEngine.evaluate(
          GameMode.twoTsNoOverlap,
          marked: markedCells({0, 1, 2, 5, 6, 7, 11, 16}),
        ),
        isFalse,
      );

      // Two disjoint small H shapes.
      expect(
        GameEngine.evaluate(
          GameMode.twoSmallHsNoOverlap,
          marked: markedCells({
            0,
            1,
            2,
            6,
            7,
            8,
            9,
            10,
            11,
            12,
            13,
            17,
            18,
            19,
          }),
        ),
        isTrue,
      );
      // Two overlapping small H shapes at the top-left.
      expect(
        GameEngine.evaluate(
          GameMode.twoSmallHsNoOverlap,
          marked: markedCells({0, 1, 2, 5, 6, 7, 10, 11, 12}),
        ),
        isFalse,
      );
    });

    test('two triangles plus a corner needs the marked corner outside', () {
      final twoTriangles = <int>{
        0,
        1,
        2,
        5,
        6,
        10, // top-left small right-angle triangle
        12,
        13,
        14,
        17,
        18,
        22, // bottom-right small right-angle triangle
      };
      final base = markedCells(twoTriangles);
      expect(
        GameEngine.evaluate(GameMode.twoTrianglesAndOneCorner, marked: base),
        isFalse,
      );
      expect(
        GameEngine.remainingToWin(
          GameMode.twoTrianglesAndOneCorner,
          marked: base,
        ),
        1,
      );
      expect(
        GameEngine.evaluate(
          GameMode.twoTrianglesAndOneCorner,
          marked: markedCells({...twoTriangles, 4}),
        ),
        isTrue,
      );
      expect(
        GameEngine.evaluate(
          GameMode.twoRightAngleTriangles,
          marked: markedCells(twoTriangles),
        ),
        isTrue,
      );
    });

    test('corner-threshold and rectangle composite modes', () {
      // Disjoint rectangles [6,7,8,11,12,13] and [16,17,18,21,22,23].
      final baseRectangles = <int>{6, 7, 8, 11, 12, 13, 16, 17, 18, 21, 22, 23};
      final base = markedCells(baseRectangles);

      expect(GameEngine.evaluate(GameMode.twoRectangles, marked: base), isTrue);
      expect(
        GameEngine.remainingToWin(GameMode.twoRectangles, marked: base),
        0,
      );

      expect(
        GameEngine.evaluate(GameMode.twoRectanglesAndOneCorner, marked: base),
        isFalse,
      );
      expect(
        GameEngine.remainingToWin(
          GameMode.twoRectanglesAndOneCorner,
          marked: base,
        ),
        1,
      );
      expect(
        GameEngine.evaluate(
          GameMode.twoRectanglesAndOneCorner,
          marked: markedCells({...baseRectangles, 0}),
        ),
        isTrue,
      );

      expect(
        GameEngine.evaluate(
          GameMode.twoRectanglesAndTwoCorners,
          marked: markedCells({...baseRectangles, 0}),
        ),
        isFalse,
      );
      expect(
        GameEngine.remainingToWin(
          GameMode.twoRectanglesAndTwoCorners,
          marked: markedCells({...baseRectangles, 0}),
        ),
        1,
      );
      final result = GameEngine.check(
        GameMode.twoRectanglesAndTwoCorners,
        marked: markedCells({...baseRectangles, 0, 4}),
      );
      expect(result.hasWin, isTrue);
      expect(result.winningCells, containsAll(baseRectangles));
      expect(result.winningCells, containsAll(<int>[0, 4]));

      // A small H plus a disjoint line / rectangle.
      final h = GamePatternChecks.smallHShapes.first.toSet();
      expect(h, <int>{0, 2, 5, 6, 7, 10, 12});
      final bottomRow = <int>{20, 21, 22, 23, 24};
      expect(
        GameEngine.evaluate(
          GameMode.oneHAndOneLine,
          marked: markedCells({...h, ...bottomRow}),
        ),
        isTrue,
      );
      final rectangle = GamePatternChecks.rectangles[11].toSet();
      expect(rectangle, <int>{17, 18, 19, 22, 23, 24});
      expect(
        GameEngine.evaluate(
          GameMode.oneHAndOneRectangle,
          marked: markedCells({...h, ...rectangle}),
        ),
        isTrue,
      );
    });

    test('three-line counts use complete rows or columns', () {
      final fresh = markedCells(<int>{});
      // Each line needs 5 live marks, except the centre row/column which
      // needs 4 because cell 12 is pre-marked and skipped.
      expect(
        GameEngine.remainingToWin(GameMode.threeHorizontalLines, marked: fresh),
        14,
      );
      expect(
        GameEngine.remainingToWin(GameMode.threeVerticalLines, marked: fresh),
        14,
      );

      final twoRows = markedCells(<int>{0, 1, 2, 3, 4, 5, 6, 7, 8, 9});
      expect(
        GameEngine.evaluate(GameMode.threeHorizontalLines, marked: twoRows),
        isFalse,
      );
      expect(
        GameEngine.remainingToWin(
          GameMode.threeHorizontalLines,
          marked: twoRows,
        ),
        4,
      );

      final threeRows = markedCells(<int>{
        0,
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        15,
        16,
        17,
        18,
        19,
      });
      expect(
        GameEngine.evaluate(GameMode.threeHorizontalLines, marked: threeRows),
        isTrue,
      );
      expect(
        GameEngine.remainingToWin(
          GameMode.threeHorizontalLines,
          marked: threeRows,
        ),
        0,
      );
      expect(
        GameEngine.evaluate(GameMode.threeVerticalLines, marked: threeRows),
        isFalse,
      );
    });

    test('all modes evaluate cleanly on empty and full cards', () {
      final empty = markedCells(<int>{});
      final full = List<bool>.filled(25, true);
      for (final GameMode mode in GameMode.values) {
        expect(
          GameEngine.evaluate(mode, marked: empty),
          isFalse,
          reason: '${mode.name} should not win on an empty card',
        );
        expect(
          () => GameEngine.evaluate(mode, marked: full),
          returnsNormally,
          reason: '${mode.name} should evaluate',
        );
        expect(
          GameEngine.evaluate(mode, marked: full),
          isTrue,
          reason: '${mode.name} should win on a full card',
        );
        expect(
          GameEngine.remainingToWin(mode, marked: full),
          0,
          reason: '${mode.name} remaining on full card',
        );
      }
    });

    test('every mode has a valid pattern thumbnail', () {
      for (final GameMode mode in GameMode.values) {
        final List<int> cells = GameEngine.previewCells(mode);
        expect(cells, isNotEmpty, reason: mode.name);
        expect(cells.toSet().length, cells.length, reason: mode.name);
        expect(
          cells.every((int cell) => cell >= 0 && cell < 25),
          isTrue,
          reason: mode.name,
        );
      }
    });
  });

  group('BingoDrawer', () {
    test('draws 75 unique balls then runs dry', () {
      final drawer = BingoDrawer.standard(seed: 42);
      final seen = <int>{};
      for (var i = 0; i < 75; i++) {
        final ball = drawer.drawNext();
        expect(ball, isNotNull);
        seen.add(ball!.number);
      }
      expect(seen.length, 75);
      expect(drawer.drawNext(), isNull);
      expect(drawer.undoLast(), isNotNull);
      expect(drawer.drawNext(), isNotNull);
    });
  });

  group('BingoCard', () {
    test('fromJson rebuilds the 25-cell grid', () {
      final card = BingoCard.fromJson(<String, dynamic>{
        'id': 1,
        'cartela_no': 1,
        'bingo_numbers': <int>[
          15,
          18,
          38,
          48,
          61,
          11,
          19,
          33,
          47,
          75,
          1,
          27,
          58,
          73,
          14,
          26,
          32,
          52,
          68,
          7,
          24,
          35,
          60,
          65,
        ],
      });
      expect(card.numbers.length, 25);
      expect(card.numbers[12], BingoCard.freeCellValue);
      expect(card.cartelaNo, 1);
      expect(card.isFreeCell(12), isTrue);
      expect(card.letterForValue(1), BingoLetter.b);
      expect(card.letterForValue(75), BingoLetter.o);
      expect(card.letterForValue(0), isNull);
    });

    test('toJson round-trips', () {
      const original = <String, dynamic>{
        'id': 9,
        'cartela_no': 9,
        'bingo_numbers': <int>[
          1,
          16,
          31,
          46,
          61,
          2,
          17,
          32,
          47,
          62,
          3,
          18,
          48,
          63,
          4,
          19,
          33,
          49,
          64,
          5,
          20,
          34,
          50,
          65,
        ],
      };
      final card = BingoCard.fromJson(original);
      final back = card.toJson();
      expect(back['id'], 9);
      expect(back['cartela_no'], 9);
      expect((back['bingo_numbers'] as List<int>).length, 24);
      expect((back['bingo_numbers'] as List<int>).contains(0), isFalse);
    });
  });

  group('BingoBall', () {
    test('shortCode and displayLabel', () {
      const ball = BingoBall(letter: BingoLetter.n, number: 42);
      expect(ball.shortCode, 'N42');
      expect(ball.displayLabel, 'N 42');
    });
  });
}
