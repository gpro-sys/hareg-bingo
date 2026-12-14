import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareg_bingo/dialogs/add_card_dialog.dart';
import 'package:hareg_bingo/l10n/l10n.dart';

class _DialogHost extends StatelessWidget {
  const _DialogHost({required this.onResult});

  final ValueChanged<List<int>?> onResult;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () async {
            final List<int>? result = await AddCardDialog.show(context);
            onResult(result);
          },
          child: const Text('open-dialog'),
        ),
      ),
    );
  }
}

Widget _app(_DialogHost host, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: host,
  );
}

Future<void> _openDialog(
  WidgetTester tester,
  void Function(List<int>?) onResult, {
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    _app(_DialogHost(onResult: onResult), locale: locale),
  );
  await tester.tap(find.text('open-dialog'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('adds a row after each entry and drops the trailing empty row', (
    WidgetTester tester,
  ) async {
    List<int>? result;
    await _openDialog(tester, (List<int>? value) => result = value);

    expect(
      find.byKey(const ValueKey<String>('cartela-input-0')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('cartela-input-1')), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey<String>('cartela-input-0')),
      '12',
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('cartela-input-1')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('cartela-input-2')), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey<String>('cartela-input-1')),
      '15',
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('cartela-input-2')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const ValueKey<String>('cartela-input-2')),
      '40-42',
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('cartela-input-3')),
      findsOneWidget,
    );
    expect(find.text('Cartelas: 3 · Numbers: 5'), findsOneWidget);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(result, <int>[12, 15, 40, 41, 42]);
  });

  testWidgets('typing in a middle row does not spawn another row', (
    WidgetTester tester,
  ) async {
    await _openDialog(tester, (_) {});

    await tester.enterText(
      find.byKey(const ValueKey<String>('cartela-input-0')),
      '12',
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('cartela-input-1')),
      '15',
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('cartela-input-2')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const ValueKey<String>('cartela-input-0')),
      '12, 13',
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('cartela-input-2')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('cartela-input-3')), findsNothing);
  });

  testWidgets('invalid rows are flagged and block submit until corrected', (
    WidgetTester tester,
  ) async {
    List<int>? result;
    await _openDialog(tester, (List<int>? value) => result = value);

    await tester.enterText(
      find.byKey(const ValueKey<String>('cartela-input-0')),
      '9-3',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(
      find.text('Enter valid cartela numbers or ranges (1–20000)'),
      findsOneWidget,
    );
    expect(result, isNull);
    expect(find.byType(AddCardDialog), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('cartela-input-0')),
      '9-13',
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Enter valid cartela numbers or ranges (1–20000)'),
      findsNothing,
    );

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(result, <int>[9, 10, 11, 12, 13]);
  });

  testWidgets('empty input keeps the dialog open and shows an error', (
    WidgetTester tester,
  ) async {
    bool completed = false;
    await _openDialog(tester, (_) => completed = true);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(completed, isFalse);
    expect(find.byType(AddCardDialog), findsOneWidget);
    expect(
      find.text('Enter valid cartela numbers or ranges (1–20000)'),
      findsOneWidget,
    );
  });

  testWidgets('delete removes a row and preserves the remaining values', (
    WidgetTester tester,
  ) async {
    List<int>? result;
    await _openDialog(tester, (List<int>? value) => result = value);

    await tester.enterText(
      find.byKey(const ValueKey<String>('cartela-input-0')),
      '12',
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('cartela-remove-0')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey<String>('cartela-remove-0')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('cartela-input-0')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('cartela-input-1')), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey<String>('cartela-input-0')),
      '15',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(result, <int>[15]);
  });

  testWidgets('cancel closes the dialog and returns null', (
    WidgetTester tester,
  ) async {
    bool completed = false;
    List<int>? result;
    await _openDialog(tester, (List<int>? value) {
      completed = true;
      result = value;
    });

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(completed, isTrue);
    expect(result, isNull);
    expect(find.byType(AddCardDialog), findsNothing);
  });

  testWidgets('row labels and help text localize', (WidgetTester tester) async {
    await _openDialog(tester, (_) {}, locale: const Locale('ti'));

    expect(find.text('ካርቴላ 1'), findsOneWidget);
    expect(find.text('ካርቴላ 2'), findsNothing);
  });

  testWidgets('stays fully visible when the keyboard is open', (
    WidgetTester tester,
  ) async {
    // 900 physical px at the default device pixel ratio is a 300px keyboard.
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.reset);

    await _openDialog(tester, (_) {});

    expect(find.text('Add Bingo Card(s)'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('cartela-input-0')),
      findsOneWidget,
    );

    final Rect addButton = tester.getRect(
      find.widgetWithText(FilledButton, 'Add'),
    );
    expect(addButton.top, greaterThan(0));
    expect(addButton.bottom, lessThanOrEqualTo(300));

    // The scrollable body must still have real height; a double-counted
    // keyboard inset collapses it to zero and only the title peeks through.
    final Rect scrollBody = tester.getRect(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(SingleChildScrollView),
      ),
    );
    expect(scrollBody.height, greaterThan(150));
    expect(scrollBody.bottom, lessThanOrEqualTo(300));
  });
}
