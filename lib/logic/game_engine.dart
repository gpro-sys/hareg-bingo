/// Win-pattern evaluation for the canonical 25-cell bingo grid.
///
/// Grid layout (index -> row-major position, `12` is the FREE centre):
///
/// ```text
///  [  0  1  2  3  4 ]
///  [  5  6  7  8  9 ]
///  [ 10 11 12 13 14 ]
///  [ 15 16 17 18 19 ]
///  [ 20 21 22 23 24 ]
/// ```
library;

import '../models/bingo_card.dart';

/// Every win mode of the application, in display order.
///
/// The first sixteen entries are the original baseline modes and keep their
/// original indices and semantics. Hbret-derived modes follow, and the six
/// modes appended at the end were added later to preserve persisted indices.
enum GameMode {
  // Original baseline modes. Their indices are persisted and must stay stable:
  // horizontalAny=0, verticalAny=3, diagonal=12, fourCorners=13.
  horizontalAny,
  horizontalTouchingFree,
  horizontalNotTouchingFree,
  verticalAny,
  verticalTouchingFree,
  verticalNotTouchingFree,
  squaresAny,
  squaresTouchingFree,
  squaresNotTouchingFree,
  rectanglesAny,
  rectanglesTouchingFree,
  rectanglesNotTouchingFree,
  diagonal,
  fourCorners,
  allLines,
  fullHouse,
  // Custom and Hbret-derived modes follow the baseline modes.
  halfHouse,
  threeHorizontalLines,
  threeVerticalLines,
  threeByFourRectangle,
  threeByThreeSquareBorder,
  threeByThreeSquareAndThreeCorners,
  fourSquares,
  twoSquares,
  threeSquares,
  diagonalFromCenter,
  // Triangles
  bigIsoscelesTriangle,
  bigRightAngleTriangle,
  bigFilledYShape,
  twoRightAngleTriangles,
  twoTrianglesAndOneCorner,
  oneTriangleAndTwoSquares,
  fourByFourRightAngleTriangle,
  fourByFourTriangleAndSquare,
  // Plus / Cross / X
  bigPlus,
  bigX,
  twoXsOverlapping,
  twoPlusNoOverlap,
  twoPlusAndTwoCorners,
  // T-shaped
  bigT,
  twoTsNoOverlap,
  // H-shaped
  bigH,
  bigLHuggingL,
  twoSmallHsNoOverlap,
  // Y-shaped
  bigYShape,
  filledYAndOneCorner,
  // L-shaped
  bigL,
  // Composite patterns
  bigIsoscelesAndSmallPlus,
  bigIsoscelesAndSmallT,
  bigIsoscelesAndSquare,
  bigIsoscelesAndLine,
  isoTriangleAndTwoCorners,
  isoTriangleAndThreeCorners,
  oneHAndOneSquare,
  oneHAndTwoSquares,
  oneTAndTwoSquares,
  twoSquaresAndOnePlus,
  rectangleAnd3x3Triangle,
  plusAnd3x3Triangle,
  lineAnd3x3Square,
  hAndPlus,
  hAndT,
  hAnd3x3Triangle,
  // Remaining visible Hbret modes (appended to keep older indices stable).
  oneHAndOneRectangle,
  twoRectangles,
  // Hbret exposes this separately from oneHAndOneRectangle, but both use the
  // exact same non-overlapping H + rectangle predicate (only loop order
  // differs). Kept for index/localization compatibility; hidden from picker.
  rectangleAndH,
  twoRectanglesAndTwoCorners,
  twoRectanglesAndOneCorner,
  oneHAndOneLine,
}

extension GameModePickerX on GameMode {
  /// Whether this mode is shown in the win-pattern picker.
  ///
  /// Hbret itself has two menu entries, `oneHAndOneRectangle` (index 22) and
  /// `rectangleAndH` (index 40), whose count functions check the identical
  /// non-overlapping H + rectangle pair. Show only the first so users never
  /// see duplicate patterns, while preserving the enum index for storage.
  bool get isSelectable => this != GameMode.rectangleAndH;
}

extension GameModeLabelX on GameMode {
  /// Exact label used by the game-type picker. The `- Touching Free` /
  /// `- Not Touching Free` variants say whether the winning pattern must /
  /// must not contain the FREE centre cell.
  String get label => switch (this) {
    GameMode.horizontalAny => 'Horizontal - Any',
    GameMode.horizontalTouchingFree => 'Horizontal - Touching Free',
    GameMode.horizontalNotTouchingFree => 'Horizontal - Not Touching Free',
    GameMode.verticalAny => 'Vertical - Any',
    GameMode.verticalTouchingFree => 'Vertical - Touching Free',
    GameMode.verticalNotTouchingFree => 'Vertical - Not Touching Free',
    GameMode.threeHorizontalLines => 'Three Horizontal Lines',
    GameMode.threeVerticalLines => 'Three Vertical Lines',
    GameMode.squaresAny => 'Squares - Any',
    GameMode.squaresTouchingFree => 'Squares - Touching Free',
    GameMode.squaresNotTouchingFree => 'Squares - Not Touching Free',
    GameMode.rectanglesAny => 'Rectangles - Any',
    GameMode.rectanglesTouchingFree => 'Rectangles - Touching Free',
    GameMode.rectanglesNotTouchingFree => 'Rectangles - Not Touching Free',
    GameMode.threeByFourRectangle => '3x4 Rectangle',
    GameMode.threeByThreeSquareBorder => '3x3 Square Border',
    GameMode.threeByThreeSquareAndThreeCorners => '3x3 Square + Three Corners',
    GameMode.fourSquares => 'Four Squares',
    GameMode.twoSquares => 'Two Squares',
    GameMode.threeSquares => 'Three Squares',
    GameMode.diagonal => 'Diagonal',
    GameMode.diagonalFromCenter => 'Diagonal from Center',
    GameMode.fourCorners => 'Four Corners',
    GameMode.allLines => 'All Lines',
    GameMode.fullHouse => 'Full House',
    GameMode.halfHouse => 'Half House',
    GameMode.bigIsoscelesTriangle => 'Big Isosceles Triangle',
    GameMode.bigRightAngleTriangle => 'Big Right-Angle Triangle',
    GameMode.bigFilledYShape => 'Big Filled Y Shape',
    GameMode.twoRightAngleTriangles => 'Two Right-Angle Triangles',
    GameMode.twoTrianglesAndOneCorner => 'Two Triangles + One Corner',
    GameMode.oneTriangleAndTwoSquares => 'One Triangle + Two Squares',
    GameMode.fourByFourRightAngleTriangle => '4x4 Right-Angle Triangle',
    GameMode.fourByFourTriangleAndSquare => '4x4 Triangle + Square',
    GameMode.bigPlus => 'Big Plus',
    GameMode.bigX => 'Big X',
    GameMode.twoXsOverlapping => 'Two Overlapping Xs',
    GameMode.twoPlusNoOverlap => 'Two Pluses, No Overlap',
    GameMode.twoPlusAndTwoCorners => 'Two Pluses + Two Corners',
    GameMode.bigT => 'Big T',
    GameMode.twoTsNoOverlap => 'Two Ts, No Overlap',
    GameMode.bigH => 'Big H',
    GameMode.bigLHuggingL => 'Big L Hugging L',
    GameMode.twoSmallHsNoOverlap => 'Two Small Hs, No Overlap',
    GameMode.bigYShape => 'Big Y Shape',
    GameMode.filledYAndOneCorner => 'Filled Y + One Corner',
    GameMode.bigL => 'Big L',
    GameMode.bigIsoscelesAndSmallPlus => 'Big Isosceles + Small Plus',
    GameMode.bigIsoscelesAndSmallT => 'Big Isosceles + Small T',
    GameMode.bigIsoscelesAndSquare => 'Big Isosceles + Square',
    GameMode.bigIsoscelesAndLine => 'Big Isosceles + Line',
    GameMode.isoTriangleAndTwoCorners => 'Isosceles Triangle + Two Corners',
    GameMode.isoTriangleAndThreeCorners => 'Isosceles Triangle + Three Corners',
    GameMode.oneHAndOneSquare => 'One H + One Square',
    GameMode.oneHAndTwoSquares => 'One H + Two Squares',
    GameMode.oneTAndTwoSquares => 'One T + Two Squares',
    GameMode.twoSquaresAndOnePlus => 'Two Squares + One Plus',
    GameMode.rectangleAnd3x3Triangle => 'Rectangle + 3x3 Triangle',
    GameMode.plusAnd3x3Triangle => 'Plus + 3x3 Triangle',
    GameMode.lineAnd3x3Square => 'Line + 3x3 Square',
    GameMode.hAndPlus => 'H + Plus',
    GameMode.hAndT => 'H + T',
    GameMode.hAnd3x3Triangle => 'H + 3x3 Triangle',
    GameMode.oneHAndOneRectangle => 'One H + One Rectangle',
    GameMode.twoRectangles => 'Two Rectangles',
    GameMode.rectangleAndH => 'Rectangle + H',
    GameMode.twoRectanglesAndTwoCorners => 'Two Rectangles + Two Corners',
    GameMode.twoRectanglesAndOneCorner => 'Two Rectangles + One Corner',
    GameMode.oneHAndOneLine => 'One H + One Line',
  };
}

/// Exact pattern tables decoded from Hbret Bingo's `Cartels` implementation.
class GamePatternChecks {
  const GamePatternChecks._();

  /// Index of the FREE centre cell.
  static const int freeCellIndex = BingoCard.freeCellIndex;

  /// The five horizontal rows.
  static const List<List<int>> rows = <List<int>>[
    <int>[0, 1, 2, 3, 4],
    <int>[5, 6, 7, 8, 9],
    <int>[10, 11, freeCellIndex, 13, 14],
    <int>[15, 16, 17, 18, 19],
    <int>[20, 21, 22, 23, 24],
  ];

  /// The five vertical columns; column 2 hosts the FREE centre.
  static const List<List<int>> columns = <List<int>>[
    <int>[0, 5, 10, 15, 20],
    <int>[1, 6, 11, 16, 21],
    <int>[2, 7, freeCellIndex, 17, 22],
    <int>[3, 8, 13, 18, 23],
    <int>[4, 9, 14, 19, 24],
  ];

  /// Every 2x2 block, anchored top-left (16 shapes, 4 cells each).
  static const List<List<int>> squares = <List<int>>[
    <int>[0, 1, 5, 6],
    <int>[1, 2, 6, 7],
    <int>[2, 3, 7, 8],
    <int>[3, 4, 8, 9],
    <int>[5, 6, 10, 11],
    <int>[6, 7, 11, 12],
    <int>[7, 8, 12, 13],
    <int>[8, 9, 13, 14],
    <int>[10, 11, 15, 16],
    <int>[11, 12, 16, 17],
    <int>[12, 13, 17, 18],
    <int>[13, 14, 18, 19],
    <int>[15, 16, 20, 21],
    <int>[16, 17, 21, 22],
    <int>[17, 18, 22, 23],
    <int>[18, 19, 23, 24],
  ];

  /// Every 3-wide x 2-tall (first twelve) and 2-wide x 3-tall (last twelve)
  /// block, anchored top-left (24 shapes, 6 cells each).
  static const List<List<int>> rectangles = <List<int>>[
    <int>[0, 1, 2, 5, 6, 7],
    <int>[1, 2, 3, 6, 7, 8],
    <int>[2, 3, 4, 7, 8, 9],
    <int>[5, 6, 7, 10, 11, 12],
    <int>[6, 7, 8, 11, 12, 13],
    <int>[7, 8, 9, 12, 13, 14],
    <int>[10, 11, 12, 15, 16, 17],
    <int>[11, 12, 13, 16, 17, 18],
    <int>[12, 13, 14, 17, 18, 19],
    <int>[15, 16, 17, 20, 21, 22],
    <int>[16, 17, 18, 21, 22, 23],
    <int>[17, 18, 19, 22, 23, 24],
    <int>[0, 1, 5, 6, 10, 11],
    <int>[1, 2, 6, 7, 11, 12],
    <int>[2, 3, 7, 8, 12, 13],
    <int>[3, 4, 8, 9, 13, 14],
    <int>[5, 6, 10, 11, 15, 16],
    <int>[6, 7, 11, 12, 16, 17],
    <int>[7, 8, 12, 13, 17, 18],
    <int>[8, 9, 13, 14, 18, 19],
    <int>[10, 11, 15, 16, 20, 21],
    <int>[11, 12, 16, 17, 21, 22],
    <int>[12, 13, 17, 18, 22, 23],
    <int>[13, 14, 18, 19, 23, 24],
  ];

  /// Exact 3x4 and 4x3 rectangles (12 shapes, 12 cells each).
  static final List<List<int>> rectangles3x4 = _buildRectangles3x4();

  /// The two diagonals; both pass through the FREE centre (baseline mode).
  static const List<List<int>> diagonals = <List<int>>[
    <int>[0, 6, freeCellIndex, 18, 24],
    <int>[4, 8, freeCellIndex, 16, 20],
  ];

  /// The four corners, in Hbret's fixed order.
  static const List<int> fourCorners = <int>[0, 4, 20, 24];

  /// Every cell of the grid, FREE centre included. Full-grid modes require
  /// the caller's marked list to pre-mark cell 12 (the app always does).
  static const List<int> everyCell = <int>[
    0, 1, 2, 3, 4, //
    5, 6, 7, 8, 9, //
    10, 11, 12, 13, 14, //
    15, 16, 17, 18, 19, //
    20, 21, 22, 23, 24, //
  ];

  /// Non-free cells only (24 cells).
  static const List<int> everyNonFreeCell = <int>[
    0, 1, 2, 3, 4, //
    5, 6, 7, 8, 9, //
    10, 11, 13, 14, //
    15, 16, 17, 18, 19, //
    20, 21, 22, 23, 24, //
  ];

  // -------------------------------------------------------------------------
  // Exact Hbret shape tables.
  // -------------------------------------------------------------------------

  /// The 12 static large isosceles triangles (9 cells each).
  static const List<List<int>> isoTriangles = <List<int>>[
    <int>[2, 6, 7, 8, 10, 11, 12, 13, 14],
    <int>[7, 11, 12, 13, 15, 16, 17, 18, 19],
    <int>[12, 16, 17, 18, 20, 21, 22, 23, 24],
    <int>[0, 1, 2, 3, 4, 6, 7, 8, 12],
    <int>[5, 6, 7, 8, 9, 11, 12, 13, 17],
    <int>[10, 11, 12, 13, 14, 16, 17, 18, 22],
    <int>[0, 5, 6, 10, 11, 12, 15, 16, 20],
    <int>[1, 6, 7, 11, 12, 13, 16, 17, 21],
    <int>[2, 7, 8, 12, 13, 14, 17, 18, 22],
    <int>[4, 8, 9, 12, 13, 14, 18, 19, 24],
    <int>[3, 7, 8, 11, 12, 13, 17, 18, 23],
    <int>[2, 6, 7, 10, 11, 12, 16, 17, 22],
  ];

  /// The 4 static filled Y shapes (11 cells each).
  static const List<List<int>> filledYShapes = <List<int>>[
    <int>[0, 1, 2, 3, 4, 6, 7, 8, 12, 17, 22],
    <int>[2, 7, 12, 16, 17, 18, 20, 21, 22, 23, 24],
    <int>[4, 8, 9, 10, 11, 12, 13, 14, 18, 19, 24],
    <int>[0, 5, 6, 10, 11, 12, 13, 14, 15, 16, 20],
  ];

  /// The 4 static large right-angle triangles (15 cells each).
  static const List<List<int>> bigRightAngleTriangleShapes = <List<int>>[
    <int>[0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 12, 15, 16, 20],
    <int>[0, 1, 2, 3, 4, 6, 7, 8, 9, 12, 13, 14, 18, 19, 24],
    <int>[0, 5, 6, 10, 11, 12, 15, 16, 17, 18, 20, 21, 22, 23, 24],
    <int>[4, 8, 9, 12, 13, 14, 16, 17, 18, 19, 20, 21, 22, 23, 24],
  ];

  /// The 4 static big Y shapes (7 cells each).
  static const List<List<int>> bigYShapes = <List<int>>[
    <int>[0, 4, 6, 8, 12, 17, 22],
    <int>[2, 7, 12, 16, 18, 20, 24],
    <int>[4, 8, 10, 11, 12, 18, 24],
    <int>[0, 6, 12, 13, 14, 16, 20],
  ];

  /// The 4 static big L-hugging-L shapes (16 cells each).
  static const List<List<int>> bigLHuggingLShapes = <List<int>>[
    <int>[0, 1, 5, 6, 10, 11, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24],
    <int>[3, 4, 8, 9, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24],
    <int>[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 15, 16, 20, 21],
    <int>[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 13, 14, 18, 19, 23, 24],
  ];

  /// The 4 static big T shapes (9 cells each).
  static const List<List<int>> bigTShapes = <List<int>>[
    <int>[0, 1, 2, 3, 4, 7, 12, 17, 22],
    <int>[2, 7, 12, 17, 20, 21, 22, 23, 24],
    <int>[0, 5, 10, 11, 12, 13, 14, 15, 20],
    <int>[4, 9, 10, 11, 12, 13, 14, 19, 24],
  ];

  /// The 4 static diagonal-from-center shapes (13 cells each).
  static const List<List<int>> diagonalFromCenterShapes = <List<int>>[
    <int>[0, 4, 5, 8, 10, 12, 15, 16, 20, 21, 22, 23, 24],
    <int>[0, 1, 2, 3, 4, 5, 6, 10, 12, 15, 18, 20, 24],
    <int>[0, 1, 2, 3, 4, 8, 9, 12, 14, 16, 19, 20, 24],
    <int>[0, 4, 6, 9, 12, 14, 18, 19, 20, 21, 22, 23, 24],
  ];

  /// The 4 static big L shapes (9 cells each).
  static const List<List<int>> bigLShapes = <List<int>>[
    <int>[0, 5, 10, 15, 20, 21, 22, 23, 24],
    <int>[4, 9, 14, 19, 20, 21, 22, 23, 24],
    <int>[0, 1, 2, 3, 4, 5, 10, 15, 20],
    <int>[0, 1, 2, 3, 4, 9, 14, 19, 24],
  ];

  /// Big plus: 8 cells; the FREE centre is intentionally not part of the
  /// decoded shape table.
  static const List<int> bigPlus = <int>[2, 7, 10, 11, 13, 14, 17, 22];

  /// Big X: 8 cells; the FREE centre is intentionally not part of the
  /// decoded shape table.
  static const List<int> bigX = <int>[0, 4, 6, 8, 16, 18, 20, 24];

  /// Big H: 12 cells; the middle bar excludes the FREE centre.
  static const List<int> bigH = <int>[
    0,
    4,
    5,
    9,
    10,
    11,
    13,
    14,
    15,
    19,
    20,
    24,
  ];

  /// Five rows plus five columns (Hbret `_allCompletedLines`, no diagonals).
  static final List<List<int>> completedLines = _buildCompletedLines();

  /// The 18 small H / rotated-H shapes (7 cells each).
  static final List<List<int>> smallHShapes = _buildSmallHShapes();

  /// The 9 small plus shapes (5 cells each).
  static final List<List<int>> plusShapes = _buildPlusShapes();

  /// The 9 small X shapes (5 cells each).
  static final List<List<int>> xShapes = _buildXShapes();

  /// The 36 small T shapes (4 orientations x 9 positions, 5 cells each).
  static final List<List<int>> tShapes = _buildTShapes();

  /// The 36 small right-angle triangles (9 windows x 4 orientations, 6 cells).
  static final List<List<int>> rightAngleTriangles =
      _buildRightAngleTriangles();

  /// The 9 complete 3x3 blocks (9 cells each).
  static final List<List<int>> threeByThreeSquares =
      _buildThreeByThreeSquares();

  /// The 16 four-by-four right-angle triangles (10 cells each).
  static final List<List<int>> fourByFourTriangles =
      _buildFourByFourTriangles();

  /// Whether [cells] includes the FREE centre cell.
  static bool touchesFree(List<int> cells) => cells.contains(freeCellIndex);

  static List<List<int>> _buildCompletedLines() => <List<int>>[
    for (final List<int> row in rows) List<int>.of(row),
    for (final List<int> column in columns) List<int>.of(column),
  ];

  static List<List<int>> _buildRectangles3x4() {
    final List<List<int>> result = <List<int>>[];
    // 3 tall x 4 wide.
    for (int r = 0; r <= 2; r++) {
      for (int c = 0; c <= 1; c++) {
        final int a = 5 * r + c;
        result.add(<int>[
          a,
          a + 1,
          a + 2,
          a + 3,
          a + 5,
          a + 6,
          a + 7,
          a + 8,
          a + 10,
          a + 11,
          a + 12,
          a + 13,
        ]);
      }
    }
    // 4 tall x 3 wide.
    for (int r = 0; r <= 1; r++) {
      for (int c = 0; c <= 2; c++) {
        final int a = 5 * r + c;
        result.add(<int>[
          a,
          a + 1,
          a + 2,
          a + 5,
          a + 6,
          a + 7,
          a + 10,
          a + 11,
          a + 12,
          a + 15,
          a + 16,
          a + 17,
        ]);
      }
    }
    return result;
  }

  static List<List<int>> _buildSmallHShapes() {
    final List<List<int>> result = <List<int>>[];
    for (int r = 0; r <= 2; r++) {
      for (int c = 0; c <= 2; c++) {
        final int a = 5 * r + c;
        result.add(<int>[a, a + 2, a + 5, a + 6, a + 7, a + 10, a + 12]);
        result.add(<int>[a, a + 1, a + 2, a + 6, a + 10, a + 11, a + 12]);
      }
    }
    return result;
  }

  static List<List<int>> _buildPlusShapes() {
    final List<List<int>> result = <List<int>>[];
    for (int r = 1; r <= 3; r++) {
      for (int c = 1; c <= 3; c++) {
        final int center = 5 * r + c;
        result.add(<int>[
          center,
          center - 5,
          center + 5,
          center - 1,
          center + 1,
        ]);
      }
    }
    return result;
  }

  static List<List<int>> _buildXShapes() {
    final List<List<int>> result = <List<int>>[];
    for (int r = 1; r <= 3; r++) {
      for (int c = 1; c <= 3; c++) {
        final int center = 5 * r + c;
        result.add(<int>[
          center,
          center - 6,
          center - 4,
          center + 4,
          center + 6,
        ]);
      }
    }
    return result;
  }

  static List<List<int>> _buildTShapes() {
    final List<List<int>> result = <List<int>>[];
    // Stem down, bar on top.
    for (int r = 2; r <= 4; r++) {
      for (int c = 1; c <= 3; c++) {
        final int stem = 5 * r + c;
        final int bar = 5 * (r - 2) + c;
        result.add(<int>[stem, stem - 5, bar - 1, bar, bar + 1]);
      }
    }
    // Stem up, bar on bottom.
    for (int r = 0; r <= 2; r++) {
      for (int c = 1; c <= 3; c++) {
        final int stem = 5 * r + c;
        final int bar = 5 * (r + 2) + c;
        result.add(<int>[stem, stem + 5, bar, bar - 1, bar + 1]);
      }
    }
    // Stem pointing right, bar on left.
    for (int r = 1; r <= 3; r++) {
      for (int c = 2; c <= 4; c++) {
        final int tip = 5 * r + c;
        final int bar = 5 * r + (c - 2);
        result.add(<int>[tip, tip - 1, tip - 2, bar - 5, bar + 5]);
      }
    }
    // Stem pointing left, bar on right.
    for (int r = 1; r <= 3; r++) {
      for (int c = 0; c <= 2; c++) {
        final int tip = 5 * r + c;
        final int bar = 5 * r + (c + 2);
        result.add(<int>[tip, tip + 1, tip + 2, bar - 5, bar + 5]);
      }
    }
    return result;
  }

  static List<List<int>> _buildRightAngleTriangles() {
    final List<List<int>> result = <List<int>>[];
    for (int r = 0; r <= 2; r++) {
      for (int c = 0; c <= 2; c++) {
        final int a = 5 * r + c;
        final int b = a + 5;
        final int cc = a + 10;
        // Top-left.
        result.add(<int>[a, a + 1, a + 2, b, b + 1, cc]);
        // Top-right.
        result.add(<int>[a, a + 1, a + 2, b + 1, b + 2, cc + 2]);
        // Bottom-left.
        result.add(<int>[a, b, b + 1, cc, cc + 1, cc + 2]);
        // Bottom-right.
        result.add(<int>[a + 2, b + 1, b + 2, cc, cc + 1, cc + 2]);
      }
    }
    return result;
  }

  static List<List<int>> _buildThreeByThreeSquares() {
    final List<List<int>> result = <List<int>>[];
    for (int r = 0; r <= 2; r++) {
      for (int c = 0; c <= 2; c++) {
        final int a = 5 * r + c;
        result.add(<int>[
          a,
          a + 1,
          a + 2,
          a + 5,
          a + 6,
          a + 7,
          a + 10,
          a + 11,
          a + 12,
        ]);
      }
    }
    return result;
  }

  static List<List<int>> _buildFourByFourTriangles() {
    final List<List<int>> result = <List<int>>[];
    for (int r = 0; r <= 1; r++) {
      for (int c = 0; c <= 1; c++) {
        final int a = 5 * r + c;
        result.add(<int>[
          a,
          a + 1,
          a + 2,
          a + 3,
          a + 5,
          a + 6,
          a + 7,
          a + 10,
          a + 11,
          a + 15,
        ]);
        result.add(<int>[
          a,
          a + 1,
          a + 2,
          a + 3,
          a + 6,
          a + 7,
          a + 8,
          a + 12,
          a + 13,
          a + 18,
        ]);
        result.add(<int>[
          a,
          a + 5,
          a + 6,
          a + 10,
          a + 11,
          a + 12,
          a + 15,
          a + 16,
          a + 17,
          a + 18,
        ]);
        result.add(<int>[
          a + 3,
          a + 7,
          a + 8,
          a + 11,
          a + 12,
          a + 13,
          a + 15,
          a + 16,
          a + 17,
          a + 18,
        ]);
      }
    }
    return result;
  }
}

/// Outcome of [GameEngine.check] for one card.
class WinCheckResult {
  const WinCheckResult({
    required this.mode,
    required this.hasWin,
    required this.winningCells,
    required this.kindLabel,
  });

  final GameMode mode;
  final bool hasWin;

  /// Cells of the first completed pattern; empty when no win.
  final List<int> winningCells;

  /// Display label of [mode] (e.g. `Horizontal - Any`).
  final String kindLabel;

  @override
  String toString() =>
      'WinCheckResult(${mode.name}: ${hasWin ? 'WIN' : 'no win'}, '
      '${winningCells.length} winning cells)';
}

class _Analysis {
  const _Analysis({
    required this.win,
    required this.missing,
    required this.cells,
  });

  final bool win;
  final int missing;
  final List<int> cells;
}

/// Win-pattern evaluation engine.
class GameEngine {
  const GameEngine._();

  static const int _impossible = 1 << 20;

  /// Whether every cell of [shape] is marked. This mirrors Hbret's
  /// `_isCompleteShape` (no implicit FREE handling).
  static bool _complete(List<int> shape, List<bool> marked) {
    for (final int cell in shape) {
      if (!marked[cell]) {
        return false;
      }
    }
    return true;
  }

  static int _missing(List<int> shape, List<bool> marked) {
    int missing = 0;
    for (final int cell in shape) {
      if (!marked[cell]) {
        missing++;
      }
    }
    return missing;
  }

  /// Hbret's line counters skip cell 12 and treat it as complete.
  static int _missingLine(List<int> line, List<bool> marked) {
    int missing = 0;
    for (final int cell in line) {
      if (cell == GamePatternChecks.freeCellIndex) {
        continue;
      }
      if (!marked[cell]) {
        missing++;
      }
    }
    return missing;
  }

  static bool _overlaps(List<int> a, List<int> b) {
    for (final int cell in a) {
      if (b.contains(cell)) {
        return true;
      }
    }
    return false;
  }

  static bool _overlapsSet(List<int> shape, Set<int> used) {
    for (final int cell in shape) {
      if (used.contains(cell)) {
        return true;
      }
    }
    return false;
  }

  static List<int> _unionCells(Iterable<List<int>> shapes) {
    final Set<int> cells = <int>{};
    for (final List<int> shape in shapes) {
      cells.addAll(shape);
    }
    return cells.toList();
  }

  /// Minimum number of additional marks needed for the corners outside
  /// [used] to satisfy [needed], or null when there are not enough corners
  /// outside the shape at all.
  static int? _cornerDeficit(List<bool> marked, Set<int> used, int needed) {
    int available = 0;
    int markedOutside = 0;
    for (final int corner in GamePatternChecks.fourCorners) {
      if (used.contains(corner)) {
        continue;
      }
      available++;
      if (marked[corner]) {
        markedOutside++;
      }
    }
    if (available < needed) {
      return null;
    }
    return needed > markedOutside ? needed - markedOutside : 0;
  }

  static List<int> _addWitnessCorners(
    Iterable<int> cells,
    List<bool> marked,
    int needed,
  ) {
    final Set<int> result = <int>{...cells};
    int added = 0;
    for (final int corner in GamePatternChecks.fourCorners) {
      if (added >= needed) {
        break;
      }
      if (!result.contains(corner) && marked[corner]) {
        result.add(corner);
        added++;
      }
    }
    return result.toList();
  }

  /// Best (first complete, or fewest marks missing) shape in [shapes].
  static _Analysis _bestShape(List<List<int>> shapes, List<bool> marked) {
    int best = _impossible;
    List<int> cells = const <int>[];
    for (final List<int> shape in shapes) {
      final int missing = _missing(shape, marked);
      if (missing < best) {
        best = missing;
        if (missing == 0) {
          cells = List<int>.of(shape);
          break;
        }
      }
    }
    if (best == _impossible) {
      return const _Analysis(win: false, missing: _impossible, cells: <int>[]);
    }
    if (best == 0) {
      return _Analysis(win: true, missing: 0, cells: cells);
    }
    return _Analysis(win: false, missing: best, cells: const <int>[]);
  }

  /// Best shape from [shapes] that also leaves at least [needed] marked
  /// corners outside it.
  static _Analysis _bestShapeWithCorners(
    List<List<int>> shapes,
    int needed,
    List<bool> marked,
  ) {
    int best = _impossible;
    List<int> bestCells = const <int>[];
    for (final List<int> shape in shapes) {
      final int base = _missing(shape, marked);
      if (base >= best) {
        continue;
      }
      final Set<int> used = shape.toSet();
      final int? deficit = _cornerDeficit(marked, used, needed);
      if (deficit == null) {
        continue;
      }
      final int cost = base + deficit;
      if (cost < best) {
        best = cost;
        if (cost == 0) {
          bestCells = _addWitnessCorners(shape, marked, needed);
        }
      }
    }
    if (best == _impossible) {
      return const _Analysis(win: false, missing: _impossible, cells: <int>[]);
    }
    if (best == 0) {
      return _Analysis(win: true, missing: 0, cells: bestCells);
    }
    return _Analysis(win: false, missing: best, cells: const <int>[]);
  }

  /// Minimal additions to complete [needed] lines from [lines]. Used for
  /// horizontal/vertical line modes, where the lines are disjoint.
  static _Analysis _bestLineCount(
    List<List<int>> lines,
    int needed,
    List<bool> marked,
  ) {
    if (lines.length < needed) {
      return const _Analysis(win: false, missing: _impossible, cells: <int>[]);
    }
    final List<int> misses = <int>[
      for (final List<int> line in lines) _missingLine(line, marked),
    ];
    final List<int> sorted = List<int>.of(misses)..sort();
    int total = 0;
    for (int i = 0; i < needed; i++) {
      total += sorted[i];
    }
    List<int> cells = const <int>[];
    if (total == 0) {
      final List<List<int>> chosen = <List<int>>[];
      for (int i = 0; i < lines.length && chosen.length < needed; i++) {
        if (misses[i] == 0) {
          chosen.add(lines[i]);
        }
      }
      cells = _unionCells(chosen);
    }
    return _Analysis(win: total == 0, missing: total, cells: cells);
  }

  /// Best pair of disjoint shapes, optionally requiring marked corners
  /// outside their union.
  static _Analysis _bestDisjointPair(
    List<List<int>> fam1,
    List<List<int>> fam2,
    List<bool> marked, {
    bool sameFamily = false,
    int cornersNeeded = 0,
  }) {
    final List<int> miss1 = <int>[
      for (final List<int> shape in fam1) _missing(shape, marked),
    ];
    final List<int> miss2 = sameFamily
        ? miss1
        : <int>[for (final List<int> shape in fam2) _missing(shape, marked)];
    int best = _impossible;
    List<int> bestCells = const <int>[];
    for (int i = 0; i < fam1.length; i++) {
      final List<int> a = fam1[i];
      for (int j = sameFamily ? i + 1 : 0; j < fam2.length; j++) {
        final List<int> b = fam2[j];
        if (_overlaps(a, b)) {
          continue;
        }
        int cost = miss1[i] + miss2[j];
        if (cost >= best) {
          continue;
        }
        List<int>? witness;
        if (cornersNeeded > 0) {
          final Set<int> used = <int>{...a, ...b};
          final int? deficit = _cornerDeficit(marked, used, cornersNeeded);
          if (deficit == null) {
            continue;
          }
          cost += deficit;
          if (cost >= best) {
            continue;
          }
          if (cost == 0) {
            witness = _addWitnessCorners(used, marked, cornersNeeded);
          }
        } else if (cost == 0) {
          witness = _unionCells(<List<int>>[a, b]);
        }
        if (cost < best) {
          best = cost;
          if (cost == 0) {
            bestCells = witness!;
          }
        }
      }
    }
    if (best == _impossible) {
      return const _Analysis(win: false, missing: _impossible, cells: <int>[]);
    }
    if (best == 0) {
      return _Analysis(win: true, missing: 0, cells: bestCells);
    }
    return _Analysis(win: false, missing: best, cells: const <int>[]);
  }

  /// Best selection of [limit] pairwise non-overlapping shapes from
  /// [shapes], matching Hbret's backtracking selections (e.g. two squares,
  /// three squares, four squares, non-overlapping Ts/plus/Xs/Hs).
  static _Analysis _bestDisjointSelection(
    List<List<int>> shapes,
    int limit,
    List<bool> marked,
  ) {
    if (limit <= 0) {
      return const _Analysis(win: true, missing: 0, cells: <int>[]);
    }
    if (shapes.length < limit) {
      return const _Analysis(win: false, missing: _impossible, cells: <int>[]);
    }
    final List<int> misses = <int>[
      for (final List<int> shape in shapes) _missing(shape, marked),
    ];
    int best = _impossible;
    List<int> bestCells = const <int>[];
    final List<int> selected = <int>[];
    final Set<int> used = <int>{};

    void search(int start, int cost) {
      if (selected.length == limit) {
        if (cost < best) {
          best = cost;
          bestCells = _unionCells(<List<int>>[
            for (final int index in selected) shapes[index],
          ]);
        }
        return;
      }
      if (cost >= best) {
        return;
      }
      final int need = limit - selected.length;
      if (shapes.length - start < need) {
        return;
      }
      for (int i = start; i <= shapes.length - need; i++) {
        final int nextCost = cost + misses[i];
        if (nextCost >= best) {
          continue;
        }
        final List<int> shape = shapes[i];
        if (_overlapsSet(shape, used)) {
          continue;
        }
        for (final int cell in shape) {
          used.add(cell);
        }
        selected.add(i);
        search(i + 1, nextCost);
        selected.removeLast();
        for (final int cell in shape) {
          used.remove(cell);
        }
      }
    }

    search(0, 0);
    if (best == _impossible) {
      return const _Analysis(win: false, missing: _impossible, cells: <int>[]);
    }
    if (best == 0) {
      return _Analysis(win: true, missing: 0, cells: bestCells);
    }
    return _Analysis(win: false, missing: best, cells: const <int>[]);
  }

  /// One complete shape from [primaryFamily] plus two mutually disjoint
  /// squares, all disjoint from the primary shape.
  static _Analysis _bestPrimaryAndTwoSquares(
    List<List<int>> primaryFamily,
    List<bool> marked,
  ) {
    final List<List<int>> squares = GamePatternChecks.squares;
    final List<int> missSquares = <int>[
      for (final List<int> square in squares) _missing(square, marked),
    ];
    final List<int> missPrimary = <int>[
      for (final List<int> shape in primaryFamily) _missing(shape, marked),
    ];
    int best = _impossible;
    List<int> bestCells = const <int>[];
    for (int i = 0; i < squares.length; i++) {
      for (int j = i + 1; j < squares.length; j++) {
        if (_overlaps(squares[i], squares[j])) {
          continue;
        }
        final int squareCost = missSquares[i] + missSquares[j];
        if (squareCost >= best) {
          continue;
        }
        final Set<int> squareCells = <int>{...squares[i], ...squares[j]};
        for (int k = 0; k < primaryFamily.length; k++) {
          final int cost = squareCost + missPrimary[k];
          if (cost >= best) {
            continue;
          }
          final List<int> primary = primaryFamily[k];
          if (_overlapsSet(primary, squareCells)) {
            continue;
          }
          best = cost;
          if (cost == 0) {
            bestCells = <int>{...primary, ...squareCells}.toList();
          }
        }
      }
    }
    if (best == _impossible) {
      return const _Analysis(win: false, missing: _impossible, cells: <int>[]);
    }
    if (best == 0) {
      return _Analysis(win: true, missing: 0, cells: bestCells);
    }
    return _Analysis(win: false, missing: best, cells: const <int>[]);
  }

  /// Whether every row and every column is complete (== every cell marked).
  static bool _allLinesComplete(List<bool> marked) {
    for (final List<int> row in GamePatternChecks.rows) {
      if (!_complete(row, marked)) {
        return false;
      }
    }
    for (final List<int> column in GamePatternChecks.columns) {
      if (!_complete(column, marked)) {
        return false;
      }
    }
    return true;
  }

  static _Analysis _analyze(GameMode mode, List<bool> marked) {
    if (marked.length < BingoCard.cellCount) {
      throw ArgumentError.value(marked, 'marked', 'length must be 25');
    }

    switch (mode) {
      // ------------------------- Baseline modes ---------------------------
      case GameMode.horizontalAny:
        return _bestShape(GamePatternChecks.rows, marked);
      case GameMode.horizontalTouchingFree:
        return _bestShape(<List<int>>[GamePatternChecks.rows[2]], marked);
      case GameMode.horizontalNotTouchingFree:
        return _bestShape(<List<int>>[
          GamePatternChecks.rows[0],
          GamePatternChecks.rows[1],
          GamePatternChecks.rows[3],
          GamePatternChecks.rows[4],
        ], marked);
      case GameMode.verticalAny:
        return _bestShape(GamePatternChecks.columns, marked);
      case GameMode.verticalTouchingFree:
        return _bestShape(<List<int>>[GamePatternChecks.columns[2]], marked);
      case GameMode.verticalNotTouchingFree:
        return _bestShape(<List<int>>[
          GamePatternChecks.columns[0],
          GamePatternChecks.columns[1],
          GamePatternChecks.columns[3],
          GamePatternChecks.columns[4],
        ], marked);
      case GameMode.squaresAny:
        return _bestShape(GamePatternChecks.squares, marked);
      case GameMode.squaresTouchingFree:
        return _bestShape(
          GamePatternChecks.squares
              .where(GamePatternChecks.touchesFree)
              .toList(),
          marked,
        );
      case GameMode.squaresNotTouchingFree:
        return _bestShape(
          GamePatternChecks.squares
              .where((List<int> cells) => !GamePatternChecks.touchesFree(cells))
              .toList(),
          marked,
        );
      case GameMode.rectanglesAny:
        return _bestShape(GamePatternChecks.rectangles, marked);
      case GameMode.rectanglesTouchingFree:
        return _bestShape(
          GamePatternChecks.rectangles
              .where(GamePatternChecks.touchesFree)
              .toList(),
          marked,
        );
      case GameMode.rectanglesNotTouchingFree:
        return _bestShape(
          GamePatternChecks.rectangles
              .where((List<int> cells) => !GamePatternChecks.touchesFree(cells))
              .toList(),
          marked,
        );
      case GameMode.diagonal:
        return _bestShape(GamePatternChecks.diagonals, marked);
      case GameMode.fourCorners:
        return _bestShape(<List<int>>[GamePatternChecks.fourCorners], marked);
      case GameMode.allLines:
        int allLinesMissing = 0;
        for (final int cell in GamePatternChecks.everyCell) {
          if (cell != GamePatternChecks.freeCellIndex && !marked[cell]) {
            allLinesMissing++;
          }
        }
        final bool allLinesWin = _allLinesComplete(marked);
        return _Analysis(
          win: allLinesWin,
          missing: allLinesMissing,
          cells: allLinesWin ? GamePatternChecks.everyCell : const <int>[],
        );
      case GameMode.fullHouse:
        int fullHouseMissing = 0;
        for (final int cell in GamePatternChecks.everyCell) {
          if (cell != GamePatternChecks.freeCellIndex && !marked[cell]) {
            fullHouseMissing++;
          }
        }
        final bool fullHouseWin = _complete(
          GamePatternChecks.everyCell,
          marked,
        );
        return _Analysis(
          win: fullHouseWin,
          missing: fullHouseMissing,
          cells: fullHouseWin ? GamePatternChecks.everyCell : const <int>[],
        );
      case GameMode.halfHouse:
        int halfHouseMissing = 0;
        for (final int cell in GamePatternChecks.everyNonFreeCell) {
          if (!marked[cell]) {
            halfHouseMissing++;
          }
        }
        final bool halfHouseWin = halfHouseMissing <= 1;
        return _Analysis(
          win: halfHouseWin,
          missing: halfHouseMissing > 1 ? halfHouseMissing - 1 : 0,
          cells: halfHouseWin
              ? GamePatternChecks.everyNonFreeCell
                    .where((int cell) => marked[cell])
                    .toList()
              : const <int>[],
        );

      // --------------------------- Hbret modes ----------------------------
      case GameMode.threeHorizontalLines:
        return _bestLineCount(GamePatternChecks.rows, 3, marked);
      case GameMode.threeVerticalLines:
        return _bestLineCount(GamePatternChecks.columns, 3, marked);
      case GameMode.threeByFourRectangle:
        return _bestShape(GamePatternChecks.rectangles3x4, marked);
      case GameMode.threeByThreeSquareBorder:
        // Hbret's 3x3 squares all include the centre and therefore overlap;
        // the decoded border counter returns 0/1 over full 3x3 squares.
        return _bestShape(GamePatternChecks.threeByThreeSquares, marked);
      case GameMode.threeByThreeSquareAndThreeCorners:
        return _bestShapeWithCorners(
          GamePatternChecks.threeByThreeSquares,
          3,
          marked,
        );
      case GameMode.fourSquares:
        return _bestDisjointSelection(GamePatternChecks.squares, 4, marked);
      case GameMode.twoSquares:
        return _bestDisjointSelection(GamePatternChecks.squares, 2, marked);
      case GameMode.threeSquares:
        return _bestDisjointSelection(GamePatternChecks.squares, 3, marked);
      case GameMode.diagonalFromCenter:
        return _bestShape(GamePatternChecks.diagonalFromCenterShapes, marked);
      case GameMode.bigIsoscelesTriangle:
        return _bestShape(GamePatternChecks.isoTriangles, marked);
      case GameMode.bigRightAngleTriangle:
        return _bestShape(
          GamePatternChecks.bigRightAngleTriangleShapes,
          marked,
        );
      case GameMode.bigFilledYShape:
        return _bestShape(GamePatternChecks.filledYShapes, marked);
      case GameMode.twoRightAngleTriangles:
        return _bestDisjointSelection(
          GamePatternChecks.rightAngleTriangles,
          2,
          marked,
        );
      case GameMode.twoTrianglesAndOneCorner:
        return _bestDisjointPair(
          GamePatternChecks.rightAngleTriangles,
          GamePatternChecks.rightAngleTriangles,
          marked,
          sameFamily: true,
          cornersNeeded: 1,
        );
      case GameMode.oneTriangleAndTwoSquares:
        return _bestPrimaryAndTwoSquares(
          GamePatternChecks.rightAngleTriangles,
          marked,
        );
      case GameMode.fourByFourRightAngleTriangle:
        return _bestShape(GamePatternChecks.fourByFourTriangles, marked);
      case GameMode.fourByFourTriangleAndSquare:
        return _bestDisjointPair(
          GamePatternChecks.fourByFourTriangles,
          GamePatternChecks.squares,
          marked,
        );
      case GameMode.bigPlus:
        return _bestShape(<List<int>>[GamePatternChecks.bigPlus], marked);
      case GameMode.bigX:
        return _bestShape(<List<int>>[GamePatternChecks.bigX], marked);
      case GameMode.twoXsOverlapping:
        return _bestDisjointSelection(GamePatternChecks.xShapes, 2, marked);
      case GameMode.twoPlusNoOverlap:
        return _bestDisjointSelection(GamePatternChecks.plusShapes, 2, marked);
      case GameMode.twoPlusAndTwoCorners:
        return _bestDisjointPair(
          GamePatternChecks.plusShapes,
          GamePatternChecks.plusShapes,
          marked,
          sameFamily: true,
          cornersNeeded: 2,
        );
      case GameMode.bigT:
        return _bestShape(GamePatternChecks.bigTShapes, marked);
      case GameMode.twoTsNoOverlap:
        return _bestDisjointSelection(GamePatternChecks.tShapes, 2, marked);
      case GameMode.bigH:
        return _bestShape(<List<int>>[GamePatternChecks.bigH], marked);
      case GameMode.bigLHuggingL:
        return _bestShape(GamePatternChecks.bigLHuggingLShapes, marked);
      case GameMode.twoSmallHsNoOverlap:
        return _bestDisjointSelection(
          GamePatternChecks.smallHShapes,
          2,
          marked,
        );
      case GameMode.bigYShape:
        return _bestShape(GamePatternChecks.bigYShapes, marked);
      case GameMode.filledYAndOneCorner:
        return _bestShapeWithCorners(
          GamePatternChecks.filledYShapes,
          1,
          marked,
        );
      case GameMode.bigL:
        // All four big L shapes overlap each other, so the decoded raw
        // backtracking result is effectively 1 iff any shape is complete.
        return _bestShape(GamePatternChecks.bigLShapes, marked);
      case GameMode.bigIsoscelesAndSmallPlus:
        return _bestDisjointPair(
          GamePatternChecks.isoTriangles,
          GamePatternChecks.plusShapes,
          marked,
        );
      case GameMode.bigIsoscelesAndSmallT:
        return _bestDisjointPair(
          GamePatternChecks.isoTriangles,
          GamePatternChecks.tShapes,
          marked,
        );
      case GameMode.bigIsoscelesAndSquare:
        return _bestDisjointPair(
          GamePatternChecks.isoTriangles,
          GamePatternChecks.squares,
          marked,
        );
      case GameMode.bigIsoscelesAndLine:
        return _bestDisjointPair(
          GamePatternChecks.isoTriangles,
          GamePatternChecks.completedLines,
          marked,
        );
      case GameMode.isoTriangleAndTwoCorners:
        return _bestShapeWithCorners(GamePatternChecks.isoTriangles, 2, marked);
      case GameMode.isoTriangleAndThreeCorners:
        return _bestShapeWithCorners(GamePatternChecks.isoTriangles, 3, marked);
      case GameMode.oneHAndOneSquare:
        return _bestDisjointPair(
          GamePatternChecks.smallHShapes,
          GamePatternChecks.squares,
          marked,
        );
      case GameMode.oneHAndTwoSquares:
        return _bestPrimaryAndTwoSquares(
          GamePatternChecks.smallHShapes,
          marked,
        );
      case GameMode.oneTAndTwoSquares:
        return _bestPrimaryAndTwoSquares(GamePatternChecks.tShapes, marked);
      case GameMode.twoSquaresAndOnePlus:
        return _bestPrimaryAndTwoSquares(GamePatternChecks.plusShapes, marked);
      case GameMode.rectangleAnd3x3Triangle:
        return _bestDisjointPair(
          GamePatternChecks.rectangles,
          GamePatternChecks.rightAngleTriangles,
          marked,
        );
      case GameMode.plusAnd3x3Triangle:
        return _bestDisjointPair(
          GamePatternChecks.plusShapes,
          GamePatternChecks.rightAngleTriangles,
          marked,
        );
      case GameMode.lineAnd3x3Square:
        return _bestDisjointPair(
          GamePatternChecks.completedLines,
          GamePatternChecks.threeByThreeSquares,
          marked,
        );
      case GameMode.hAndPlus:
        return _bestDisjointPair(
          GamePatternChecks.smallHShapes,
          GamePatternChecks.plusShapes,
          marked,
        );
      case GameMode.hAndT:
        return _bestDisjointPair(
          GamePatternChecks.smallHShapes,
          GamePatternChecks.tShapes,
          marked,
        );
      case GameMode.hAnd3x3Triangle:
        return _bestDisjointPair(
          GamePatternChecks.smallHShapes,
          GamePatternChecks.rightAngleTriangles,
          marked,
        );
      case GameMode.oneHAndOneRectangle:
        return _bestDisjointPair(
          GamePatternChecks.smallHShapes,
          GamePatternChecks.rectangles,
          marked,
        );
      case GameMode.twoRectangles:
        return _bestDisjointSelection(GamePatternChecks.rectangles, 2, marked);
      case GameMode.rectangleAndH:
        return _bestDisjointPair(
          GamePatternChecks.rectangles,
          GamePatternChecks.smallHShapes,
          marked,
        );
      case GameMode.twoRectanglesAndTwoCorners:
        return _bestDisjointPair(
          GamePatternChecks.rectangles,
          GamePatternChecks.rectangles,
          marked,
          sameFamily: true,
          cornersNeeded: 2,
        );
      case GameMode.twoRectanglesAndOneCorner:
        return _bestDisjointPair(
          GamePatternChecks.rectangles,
          GamePatternChecks.rectangles,
          marked,
          sameFamily: true,
          cornersNeeded: 1,
        );
      case GameMode.oneHAndOneLine:
        return _bestDisjointPair(
          GamePatternChecks.smallHShapes,
          GamePatternChecks.completedLines,
          marked,
        );
    }
  }

  /// True when [mode] is already won on the [marked] grid.
  static bool evaluate(GameMode mode, {required List<bool> marked}) {
    return _analyze(mode, marked).win;
  }

  /// Fewest additional marks needed to complete any winning pattern of
  /// [mode] on the [marked] grid. Returns `0` when the card already wins.
  static int remainingToWin(GameMode mode, {required List<bool> marked}) {
    final _Analysis analysis = _analyze(mode, marked);
    if (analysis.win) {
      return 0;
    }
    if (analysis.missing >= BingoCard.cellCount) {
      return BingoCard.cellCount;
    }
    return analysis.missing;
  }

  /// Canonical winning cells used to render a small pattern thumbnail.
  ///
  /// The witness comes from evaluating the real engine on a fully marked
  /// board, so previews always match the mode's win predicate.
  static final Map<GameMode, List<int>> _previewCache = <GameMode, List<int>>{};

  static List<int> previewCells(GameMode mode) {
    return _previewCache.putIfAbsent(mode, () {
      final List<int> cells = List<int>.of(
        check(
          mode,
          marked: List<bool>.filled(BingoCard.cellCount, true),
        ).winningCells,
      )..sort();
      return List<int>.unmodifiable(cells);
    });
  }

  /// Evaluate [mode] and describe the win (used to highlight winning cells).
  static WinCheckResult check(GameMode mode, {required List<bool> marked}) {
    final _Analysis analysis = _analyze(mode, marked);
    return WinCheckResult(
      mode: mode,
      hasWin: analysis.win,
      winningCells: analysis.win
          ? List<int>.unmodifiable(analysis.cells)
          : const <int>[],
      kindLabel: mode.label,
    );
  }
}
