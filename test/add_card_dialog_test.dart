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

Finder _inputField() => find.byKey(const ValueKey<String>('cartela-input'));
Finder _addButton() => find.byKey(const ValueKey<String>('cartela-add-button'));
Finder _finishButton() =>
    find.byKey(const ValueKey<String>('cartela-finish-button'));
Finder _listValues() =>
    find.byKey(const ValueKey<String>('cartela-list-values'));

Future<void> _addEntry(WidgetTester tester, String text) async {
  await tester.enterText(_inputField(), text);
  await tester.pump();
  await tester.tap(_addButton());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Add collects entries without closing and Finish returns them', (
    WidgetTester tester,
  ) async {
    List<int>? result;
    await _openDialog(tester, (List<int>? value) => result = value);

    expect(_inputField(), findsOneWidget);
    expect(find.byType(AddCardDialog), findsOneWidget);

    await _addEntry(tester, '12');
    expect(find.byType(AddCardDialog), findsOneWidget);
    expect(result, isNull);
    expect(find.text('12'), findsOneWidget);
    expect(tester.widget<TextField>(_inputField()).controller?.text, isEmpty);

    await _addEntry(tester, '15');
    expect(_listValues(), findsOneWidget);
    expect(find.text('12, 15'), findsOneWidget);

    await _addEntry(tester, '40-42');
    expect(find.text('12, 15, 40, 41, 42'), findsOneWidget);
    expect(find.text('5 cartelas'), findsOneWidget);
    expect(result, isNull);

    await tester.tap(_finishButton());
    await tester.pumpAndSettle();

    expect(result, <int>[12, 15, 40, 41, 42]);
    expect(find.byType(AddCardDialog), findsNothing);
  });

  testWidgets('comma lists and ranges merge duplicates in sorted order', (
    WidgetTester tester,
  ) async {
    List<int>? result;
    await _openDialog(tester, (List<int>? value) => result = value);

    await _addEntry(tester, '12, 15, 20-22');
    expect(find.text('12, 15, 20, 21, 22'), findsOneWidget);

    await _addEntry(tester, '15, 23, 20');
    expect(find.text('12, 15, 20, 21, 22, 23'), findsOneWidget);

    await tester.tap(_finishButton());
    await tester.pumpAndSettle();
    expect(result, <int>[12, 15, 20, 21, 22, 23]);
  });

  testWidgets('invalid input shows an error and blocks Add until corrected', (
    WidgetTester tester,
  ) async {
    List<int>? result;
    await _openDialog(tester, (List<int>? value) => result = value);

    await tester.enterText(_inputField(), '9-3');
    await tester.tap(_addButton());
    await tester.pumpAndSettle();

    expect(
      find.text('Enter valid cartela numbers or ranges (1–20000)'),
      findsOneWidget,
    );
    expect(_listValues(), findsNothing);
    expect(find.byType(AddCardDialog), findsOneWidget);
    expect(result, isNull);

    await tester.enterText(_inputField(), '9-13');
    await tester.pump();
    expect(
      find.text('Enter valid cartela numbers or ranges (1–20000)'),
      findsNothing,
    );

    await tester.tap(_addButton());
    await tester.pumpAndSettle();
    expect(find.text('9, 10, 11, 12, 13'), findsOneWidget);

    await tester.tap(_finishButton());
    await tester.pumpAndSettle();
    expect(result, <int>[9, 10, 11, 12, 13]);
  });

  testWidgets('empty entries show an error and Finish accepts pending input', (
    WidgetTester tester,
  ) async {
    bool completed = false;
    List<int>? result;
    await _openDialog(tester, (List<int>? value) {
      completed = true;
      result = value;
    });

    await tester.tap(_addButton());
    await tester.pumpAndSettle();
    expect(completed, isFalse);
    expect(
      find.text('Enter valid cartela numbers or ranges (1–20000)'),
      findsOneWidget,
    );

    await tester.tap(_finishButton());
    await tester.pumpAndSettle();
    expect(completed, isFalse);
    expect(find.byType(AddCardDialog), findsOneWidget);

    await tester.enterText(_inputField(), '7');
    await tester.pump();
    await tester.tap(_finishButton());
    await tester.pumpAndSettle();

    expect(completed, isTrue);
    expect(result, <int>[7]);
  });

  testWidgets('Cancel and close discard collected entries', (
    WidgetTester tester,
  ) async {
    bool completed = false;
    List<int>? result;
    await _openDialog(tester, (List<int>? value) {
      completed = true;
      result = value;
    });

    await _addEntry(tester, '12');
    await tester.tap(
      find.byKey(const ValueKey<String>('cartela-cancel-button')),
    );
    await tester.pumpAndSettle();

    expect(completed, isTrue);
    expect(result, isNull);
    expect(find.byType(AddCardDialog), findsNothing);

    completed = false;
    result = null;
    await tester.tap(find.text('open-dialog'));
    await tester.pumpAndSettle();
    await _addEntry(tester, '8');
    await tester.tap(
      find.byKey(const ValueKey<String>('cartela-close-button')),
    );
    await tester.pumpAndSettle();

    expect(completed, isTrue);
    expect(result, isNull);
    expect(find.byType(AddCardDialog), findsNothing);
  });

  testWidgets('labels, help text and buttons localize', (
    WidgetTester tester,
  ) async {
    await _openDialog(tester, (_) {}, locale: const Locale('ti'));

    expect(find.text('ቁፅሪ ካርቴላ(ታት)'), findsOneWidget);
    expect(
      find.text('ቁፅሪ ካርቴላ ወይ ገደብ ኣእቱ፣ ድሕሪኡ ወስኽ ተንክፍ። ምስ ወዳእኩም ውድእ ተንክፍ።'),
      findsOneWidget,
    );
    expect(find.text('ውድእ'), findsOneWidget);
  });

  testWidgets('stays usable when the keyboard is open', (
    WidgetTester tester,
  ) async {
    // 900 physical px at the default device pixel ratio is a 300px keyboard.
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.reset);

    await _openDialog(tester, (_) {});

    expect(find.text('Add Bingo Card(s)'), findsOneWidget);
    expect(_inputField(), findsOneWidget);

    final Rect addButton = tester.getRect(_addButton());
    expect(addButton.top, greaterThan(0));
    expect(addButton.bottom, lessThanOrEqualTo(300));

    final Rect scrollBody = tester.getRect(
      find
          .descendant(
            of: find.byType(Dialog),
            matching: find.byType(SingleChildScrollView),
          )
          .first,
    );
    expect(scrollBody.height, greaterThan(150));
    expect(scrollBody.bottom, lessThanOrEqualTo(300));

    await tester.ensureVisible(_finishButton());
    await tester.pumpAndSettle();
    final Rect finishButton = tester.getRect(_finishButton());
    expect(finishButton.top, greaterThanOrEqualTo(0));
    expect(finishButton.bottom, lessThanOrEqualTo(300));
  });
}
