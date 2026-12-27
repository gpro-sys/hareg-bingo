import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareg_bingo/widgets/last_called_strip.dart';

Widget _harness(
  List<int> numbers, {
  bool compact = false,
  bool reduceMotion = false,
}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(400, 100),
        disableAnimations: reduceMotion,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: <Widget>[
              const Text('Hareg Bingo'),
              const SizedBox(width: 6),
              LastCalledStrip(
                key: const ValueKey<String>('strip'),
                numbers: numbers,
                compact: compact,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

double _ballWidth(WidgetTester tester, int number) {
  return tester
      .getSize(find.byKey(ValueKey<String>('last-called-ball-$number')))
      .width;
}

void main() {
  testWidgets('shows newest first with three distinct descending sizes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_harness(<int>[42, 17, 63]));
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byKey(const ValueKey<String>('last-called-strip'))),
      const Size(83, 36),
    );
    expect(_ballWidth(tester, 42), 32);
    expect(_ballWidth(tester, 17), 25);
    expect(_ballWidth(tester, 63), 20);

    final double newestX = tester
        .getTopLeft(find.byKey(const ValueKey<String>('last-called-ball-42')))
        .dx;
    final double middleX = tester
        .getTopLeft(find.byKey(const ValueKey<String>('last-called-ball-17')))
        .dx;
    final double oldestX = tester
        .getTopLeft(find.byKey(const ValueKey<String>('last-called-ball-63')))
        .dx;
    expect(newestX, lessThan(middleX));
    expect(middleX, lessThan(oldestX));
  });

  testWidgets(
    'compact strip uses tighter sizes that still fit narrow headers',
    (WidgetTester tester) async {
      await tester.pumpWidget(_harness(<int>[42, 17, 63], compact: true));
      await tester.pumpAndSettle();

      expect(
        tester.getSize(find.byKey(const ValueKey<String>('last-called-strip'))),
        const Size(69, 32),
      );
      expect(_ballWidth(tester, 42), 27);
      expect(_ballWidth(tester, 17), 22);
      expect(_ballWidth(tester, 63), 16);
    },
  );

  testWidgets('new numbers animate in while older balls shrink and drop', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_harness(<int>[42, 17, 63]));
    await tester.pumpAndSettle();

    await tester.pumpWidget(_harness(<int>[27, 42, 17]));
    await tester.pump(const Duration(milliseconds: 150));

    final double newest = _ballWidth(tester, 27);
    final double middle = _ballWidth(tester, 42);
    final double oldest = _ballWidth(tester, 17);
    expect(newest, inExclusiveRange(17.6, 32));
    expect(newest, greaterThan(middle));
    expect(middle, greaterThan(oldest));
    expect(find.byKey(const ValueKey<String>('last-called-ball-63')), findsOne);

    await tester.pumpAndSettle();

    expect(_ballWidth(tester, 27), 32);
    expect(_ballWidth(tester, 42), 25);
    expect(_ballWidth(tester, 17), 20);
    expect(
      find.byKey(const ValueKey<String>('last-called-ball-63')),
      findsNothing,
    );
  });

  testWidgets('unmarking removes a ball and promotes the remaining ones', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_harness(<int>[42, 17, 63]));
    await tester.pumpAndSettle();

    await tester.pumpWidget(_harness(<int>[42, 63]));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('last-called-ball-17')),
      findsNothing,
    );
    expect(_ballWidth(tester, 42), 32);
    expect(_ballWidth(tester, 63), 25);
  });

  testWidgets('reduce motion jumps straight to final positions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_harness(<int>[42, 17, 63], reduceMotion: true));
    await tester.pump();

    await tester.pumpWidget(_harness(<int>[27, 42, 17], reduceMotion: true));
    await tester.pump();

    expect(_ballWidth(tester, 27), 32);
    expect(_ballWidth(tester, 42), 25);
    expect(_ballWidth(tester, 17), 20);
    expect(
      find.byKey(const ValueKey<String>('last-called-ball-63')),
      findsNothing,
    );
  });
}
