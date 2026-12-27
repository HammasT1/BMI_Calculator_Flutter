import 'package:bmi_calculator_app/bmi_calculator.dart';
import 'package:bmi_calculator_app/bmi_record.dart';
import 'package:bmi_calculator_app/goal.dart';
import 'package:bmi_calculator_app/history_screen.dart';
import 'package:bmi_calculator_app/history_storage.dart';
import 'package:bmi_calculator_app/progress_chart.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

BMIRecord rec(
  double weightKg,
  DateTime date, {
  UnitSystem unit = UnitSystem.metric,
}) {
  final bmi = BMICalculator.calculateBMI(weightKg, 1.75);
  return BMIRecord(
    bmi: bmi,
    category: BMICalculator.getBMICategory(bmi),
    weightKg: weightKg,
    heightCm: 175,
    unitSystem: unit,
    date: date,
  );
}

/// Newest first, as stored: 80 kg on 1 Dec -> 78 kg on 8 Dec -> 77 kg on 22 Dec.
final records = [
  rec(77, DateTime(2026, 12, 22)),
  rec(78, DateTime(2026, 12, 8)),
  rec(80, DateTime(2026, 12, 1)),
];

Future<void> pumpChart(
  WidgetTester tester,
  List<BMIRecord> records, {
  WeightGoal? goal,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: ProgressChart(records: records, goal: goal),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

LineChartData chartData(WidgetTester tester) =>
    tester.widget<LineChart>(find.byType(LineChart)).data;

void main() {
  testWidgets('needs at least two results', (tester) async {
    await pumpChart(tester, records.take(1).toList());
    expect(find.byType(LineChart), findsNothing);
    expect(find.textContaining('at least twice'), findsOneWidget);
  });

  testWidgets('BMI view: oldest to newest, spaced by date, healthy band', (
    tester,
  ) async {
    await pumpChart(tester, records);
    final data = chartData(tester);
    final spots = data.lineBarsData.single.spots;

    expect(spots.map((s) => s.x), [0, 7, 21]); // days since first result
    expect(spots.first.y, closeTo(26.1, 0.05)); // 80 kg
    expect(spots.last.y, closeTo(25.1, 0.05)); // 77 kg

    final band = data.rangeAnnotations.horizontalRangeAnnotations.single;
    expect((band.y1, band.y2), (18.5, 25.0));
    expect(data.extraLinesData.horizontalLines, isEmpty);

    expect(find.text('−1.0 since 1 Dec', findRichText: true), findsOneWidget);
    expect(find.text('3 results'), findsOneWidget);
  });

  testWidgets('weight view shows the goal line and kg change', (tester) async {
    final goal = WeightGoal(
      targetKg: 72,
      startKg: 80,
      createdAt: DateTime(2026, 12, 1),
    );
    await pumpChart(tester, records, goal: goal);
    await tester.tap(find.text('Weight'));
    await tester.pumpAndSettle();

    final data = chartData(tester);
    expect(data.lineBarsData.single.spots.map((s) => s.y), [80, 78, 77]);
    expect(data.extraLinesData.horizontalLines.single.y, 72);
    expect(data.rangeAnnotations.horizontalRangeAnnotations, isEmpty);
    // Goal line must be inside the visible range.
    expect(data.minY, lessThan(72));
    expect(
      find.text('−3.0 kg since 1 Dec', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('weight view uses pounds when the latest result is imperial', (
    tester,
  ) async {
    final imperial = [
      rec(77, DateTime(2026, 12, 22), unit: UnitSystem.imperial),
      ...records.skip(1),
    ];
    await pumpChart(tester, imperial);
    await tester.tap(find.text('Weight'));
    await tester.pumpAndSettle();
    expect(
      chartData(tester).lineBarsData.single.spots.first.y,
      closeTo(176.4, 0.05),
    );
    expect(
      find.text('−6.6 lb since 1 Dec', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('results at the same moment do not break the chart', (
    tester,
  ) async {
    final same = DateTime(2026, 12, 25, 9);
    await pumpChart(tester, [rec(70, same), rec(70, same)]);
    expect(tester.takeException(), isNull);
    expect(
      find.text('No change since 25 Dec', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('history: chart on top, swipe still deletes the right result', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    for (final r in records.reversed) {
      await HistoryStorage.add(r);
    }
    await tester.pumpWidget(const MaterialApp(home: HistoryScreen()));
    await tester.pumpAndSettle();
    expect(find.byType(LineChart), findsOneWidget);

    // Delete the newest result (77 kg).
    await tester.drag(
      find.textContaining('77.0 kg · 175.0 cm'),
      const Offset(-600, 0),
    );
    await tester.pumpAndSettle();
    final left = await HistoryStorage.load();
    expect(left.map((r) => r.weightKg), [78, 80]);
    expect(find.text('2 results'), findsOneWidget);
  });
}
