import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verger/core/month_range.dart';
import 'package:verger/ui/theme/theme.dart';
import 'package:verger/ui/widgets/inputs/app_month_range_field.dart';

void main() {
  testWidgets('pick a period, then a period across the new year', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final value = ValueNotifier<MonthRange?>(null);
    await tester.pumpWidget(
      MaterialApp(
        theme: themeData,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: ValueListenableBuilder(
              valueListenable: value,
              builder: (_, range, _) => AppMonthRangeField(
                label: 'Récolte',
                value: range,
                onChanged: (r) => value.value = r,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Choisir une période'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Mai'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Juin'));
    await tester.pumpAndSettle();
    expect(find.text('Mai – juin'), findsOneWidget); // dialog preview
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    expect(value.value, const MonthRange(5, 6));
    expect(find.text('Mai – juin'), findsOneWidget); // field

    await tester.tap(find.text('Mai – juin'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Novembre'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Février'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    expect(value.value, const MonthRange(11, 2));
    expect(find.text('Novembre – février'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Effacer la période'));
    await tester.pumpAndSettle();
    expect(value.value, isNull);
  });
}
