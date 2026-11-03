import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/ui/theme/theme.dart';
import 'package:verger/ui/widgets/inputs/app_date_field.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  Future<void> pumpField(
    WidgetTester tester,
    ValueNotifier<DateTime?> value,
  ) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: themeData,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: ValueListenableBuilder(
              valueListenable: value,
              builder: (_, date, _) => AppDateField(
                label: 'Date',
                value: date,
                clearable: true,
                onChanged: (d) => value.value = d,
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('month navigation, year grid and validation', (tester) async {
    final value = ValueNotifier<DateTime?>(DateTime(2026, 10, 9));
    await pumpField(tester, value);

    await tester.tap(find.text('09 / 10 / 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Octobre 2026'), findsOneWidget);

    // Arrows change the month.
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is PhosphorIcon && w.icon == PhosphorIconsBold.caretRight,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Novembre 2026'), findsOneWidget);
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is PhosphorIcon && w.icon == PhosphorIconsBold.caretLeft,
      ),
    );
    await tester.pumpAndSettle();

    // Month title opens the year grid.
    await tester.tap(find.text('Octobre 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2027'));
    await tester.pumpAndSettle();
    expect(find.text('Octobre 2027'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('15 octobre 2027'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    expect(value.value, DateTime(2027, 10, 15));
    expect(find.text('15 / 10 / 2027'), findsOneWidget);

    // Cancel keeps the value; the × clears it.
    await tester.tap(find.text('15 / 10 / 2027'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(value.value, DateTime(2027, 10, 15));
    await tester.tap(find.bySemanticsLabel('Effacer la date'));
    await tester.pumpAndSettle();
    expect(value.value, isNull);
    expect(find.text('Choisir une date'), findsOneWidget);
  });
}
