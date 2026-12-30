import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareg_bingo/controllers/bingo_controller.dart';
import 'package:hareg_bingo/dialogs/add_card_dialog.dart';
import 'package:hareg_bingo/l10n/l10n.dart';

class _DialogHost extends StatelessWidget {
  const _DialogHost({required this.onAdd});

  final AddCartelasCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () async {
            await AddCardDialog.show(context, onAdd: onAdd);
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
  AddCartelasCallback onAdd, {
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(_app(_DialogHost(onAdd: onAdd), locale: locale));
  await tester.tap(find.text('open-dialog'));
  await tester.pumpAndSettle();
}

AddCartelasCallback _recordingAdd(List<List<int>> calls, {Set<int>? active}) {
  final Set<int> activeCartelas = active ?? <int>{};
  return (List<int> cartelaNumbers) async {
    calls.add(List<int>.from(cartelaNumbers));
    final List<int> added = <int>[];
    final List<int> alreadyActive = <int>[];
    int? firstInvalid;
    for (final int value in cartelaNumbers) {
      if (value <= 0 || value > 20000) {
        firstInvalid ??= value;
        continue;
      }
      if (!activeCartelas.add(value)) {
        alreadyActive.add(value);
        continue;
      }
      added.add(value);
    }
    return AddCardsResult(
      addedCount: added.length,
      alreadyActiveCount: alreadyActive.length,
      firstInvalidCartela: firstInvalid,
      addedCartelaNumbers: List<int>.unmodifiable(added),
      alreadyActiveCartelaNumbers: List<int>.unmodifiable(alreadyActive),
    );
  };
}

Finder _inputField() => find.byKey(const ValueKey<String>('cartela-input'));
Finder _addButton() => find.byKey(const ValueKey<String>('cartela-add-button'));
Finder _dismissButton() =>
    find.byKey(const ValueKey<String>('cartela-dismiss-button'));
Finder _listValues() =>
    find.byKey(const ValueKey<String>('cartela-list-values'));

Future<void> _addEntry(WidgetTester tester, String text) async {
  await tester.enterText(_inputField(), text);
  await tester.pump();
  await tester.tap(_addButton());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Add updates the list live, keeps dialog open, Dismiss closes', (
    WidgetTester tester,
  ) async {
    final List<List<int>> calls = <List<int>>[];
    await _openDialog(tester, _recordingAdd(calls));

    expect(
      find.byKey(const ValueKey<String>('cartela-dialog-title')),
      findsOneWidget,
    );
    expect(find.text('Add Bingo Card(s)'), findsOneWidget);
    expect(_inputField(), findsOneWidget);
    expect(_dismissButton(), findsOneWidget);
    expect(find.byType(AddCardDialog), findsOneWidget);

    await _addEntry(tester, '12');
    expect(find.byType(AddCardDialog), findsOneWidget);
    expect(calls, <List<int>>[
      <int>[12],
    ]);
    expect(find.text('12'), findsOneWidget);
    expect(tester.widget<TextField>(_inputField()).controller?.text, isEmpty);

    await _addEntry(tester, '15');
    expect(_listValues(), findsOneWidget);
    expect(find.text('12, 15'), findsOneWidget);

    await _addEntry(tester, '40-42');
    expect(find.text('12, 15, 40, 41, 42'), findsOneWidget);
    expect(find.text('5 cartelas'), findsOneWidget);
    expect(find.text('Finish'), findsNothing);

    await tester.tap(_dismissButton());
    await tester.pumpAndSettle();

    expect(find.byType(AddCardDialog), findsNothing);
  });

  testWidgets('comma lists and ranges merge duplicates in sorted order', (
    WidgetTester tester,
  ) async {
    final List<List<int>> calls = <List<int>>[];
    await _openDialog(tester, _recordingAdd(calls));

    await _addEntry(tester, '12,15,20-22');
    expect(find.text('12, 15, 20, 21, 22'), findsOneWidget);

    await _addEntry(tester, '15,23,20');
    expect(find.text('12, 15, 20, 21, 22, 23'), findsOneWidget);
    expect(calls, <List<int>>[
      <int>[12, 15, 20, 21, 22],
      <int>[15, 20, 23],
    ]);

    await tester.tap(_dismissButton());
    await tester.pumpAndSettle();
    expect(find.byType(AddCardDialog), findsNothing);
  });

  testWidgets('invalid input shows an error and blocks Add until corrected', (
    WidgetTester tester,
  ) async {
    final List<List<int>> calls = <List<int>>[];
    await _openDialog(tester, _recordingAdd(calls));

    await tester.enterText(_inputField(), '9-3');
    await tester.tap(_addButton());
    await tester.pumpAndSettle();

    expect(
      find.text('Enter valid cartela numbers or ranges (1–20000)'),
      findsOneWidget,
    );
    expect(_listValues(), findsNothing);
    expect(calls, isEmpty);
    expect(find.byType(AddCardDialog), findsOneWidget);

    await tester.enterText(_inputField(), '9-13');
    await tester.pump();
    expect(
      find.text('Enter valid cartela numbers or ranges (1–20000)'),
      findsNothing,
    );

    await tester.tap(_addButton());
    await tester.pumpAndSettle();
    expect(calls, <List<int>>[
      <int>[9, 10, 11, 12, 13],
    ]);
    expect(find.text('9, 10, 11, 12, 13'), findsOneWidget);

    await tester.tap(_dismissButton());
    await tester.pumpAndSettle();
    expect(find.byType(AddCardDialog), findsNothing);
  });

  testWidgets('empty entry shows inline error and does not call onAdd', (
    WidgetTester tester,
  ) async {
    final List<List<int>> calls = <List<int>>[];
    await _openDialog(tester, _recordingAdd(calls));

    await tester.tap(_addButton());
    await tester.pumpAndSettle();

    expect(calls, isEmpty);
    expect(
      find.text('Enter valid cartela numbers or ranges (1–20000)'),
      findsOneWidget,
    );
    expect(find.byType(AddCardDialog), findsOneWidget);

    await tester.tap(_dismissButton());
    await tester.pumpAndSettle();
    expect(find.byType(AddCardDialog), findsNothing);
  });

  testWidgets('adding already-active cartelas lists the duplicates inline', (
    WidgetTester tester,
  ) async {
    final List<List<int>> calls = <List<int>>[];
    await _openDialog(tester, _recordingAdd(calls));

    await _addEntry(tester, '12');
    await _addEntry(tester, '15');
    await _addEntry(tester, '12');
    expect(find.text('12 is already registered'), findsOneWidget);
    await _addEntry(tester, '12, 15');

    expect(calls, <List<int>>[
      <int>[12],
      <int>[15],
      <int>[12],
      <int>[12, 15],
    ]);
    expect(find.text('12, 15 are already registered'), findsOneWidget);
    expect(tester.widget<Text>(_listValues()).data, '12, 15');
    expect(find.byType(AddCardDialog), findsOneWidget);
  });

  testWidgets('duplicate message localizes singular and plural', (
    WidgetTester tester,
  ) async {
    await _openDialog(
      tester,
      _recordingAdd(<List<int>>[], active: <int>{10, 15}),
      locale: const Locale('ti'),
    );

    await _addEntry(tester, '10');
    expect(find.text('10 ቀዲሙ ተመዝጊቡ እዩ'), findsOneWidget);

    await _addEntry(tester, '10, 15');
    expect(find.text('10, 15 ቀዲሞም ዝተመዝገቡ እዮም'), findsOneWidget);
  });

  testWidgets('input is a number keyboard restricted to digits, comma, dash', (
    WidgetTester tester,
  ) async {
    await _openDialog(tester, _recordingAdd(<List<int>>[]));

    final TextField field = tester.widget<TextField>(_inputField());
    expect(
      field.keyboardType,
      const TextInputType.numberWithOptions(signed: true, decimal: true),
    );

    await tester.enterText(_inputField(), '12a, 15-3.5');
    await tester.pump();

    expect(
      tester.widget<TextField>(_inputField()).controller?.text,
      '12,15-35',
    );
  });

  testWidgets('Dismiss closes without adding pending input', (
    WidgetTester tester,
  ) async {
    final List<List<int>> calls = <List<int>>[];
    await _openDialog(tester, _recordingAdd(calls));

    await tester.enterText(_inputField(), '12');
    await tester.pump();
    await tester.tap(_dismissButton());
    await tester.pumpAndSettle();

    expect(calls, isEmpty);
    expect(find.byType(AddCardDialog), findsNothing);
  });

  testWidgets('labels and buttons localize', (WidgetTester tester) async {
    await _openDialog(
      tester,
      _recordingAdd(<List<int>>[]),
      locale: const Locale('ti'),
    );

    expect(find.text('ካርቴላ(ታት) ቢንጎ ወስኽ'), findsOneWidget);
    expect(find.text('ኣብነት 12 ወይ 40-68'), findsOneWidget);
    expect(find.text('ወስኽ'), findsOneWidget);
    expect(find.text('ሰርዝ'), findsOneWidget);
  });

  testWidgets('stays usable when the keyboard is open', (
    WidgetTester tester,
  ) async {
    // 900 physical px at the default device pixel ratio is a 300px keyboard.
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.reset);

    await _openDialog(tester, _recordingAdd(<List<int>>[]));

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
    expect(scrollBody.height, greaterThan(100));
    expect(scrollBody.bottom, lessThanOrEqualTo(300));

    await tester.ensureVisible(_dismissButton());
    await tester.pumpAndSettle();
    final Rect dismissButton = tester.getRect(_dismissButton());
    expect(dismissButton.top, greaterThanOrEqualTo(0));
    expect(dismissButton.bottom, lessThanOrEqualTo(300));
  });
}
