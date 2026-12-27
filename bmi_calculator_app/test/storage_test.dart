import 'package:bmi_calculator_app/bmi_calculator.dart';
import 'package:bmi_calculator_app/bmi_record.dart';
import 'package:bmi_calculator_app/goal.dart';
import 'package:bmi_calculator_app/history_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

BMIRecord record(String category, {UnitSystem unit = UnitSystem.metric}) =>
    BMIRecord(
      bmi: 22.9,
      category: category,
      weightKg: 70,
      heightCm: 175,
      unitSystem: unit,
      date: DateTime(2026, 12, 25, 9, 5),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('HistoryStorage', () {
    test('starts empty', () async {
      expect(await HistoryStorage.load(), isEmpty);
    });

    test('saves newest first and keeps the unit system', () async {
      await HistoryStorage.add(record('Normal'));
      await HistoryStorage.add(record('Obese', unit: UnitSystem.imperial));
      final records = await HistoryStorage.load();
      expect(records.map((r) => r.category), ['Obese', 'Normal']);
      expect(records.first.unitSystem, UnitSystem.imperial);
      expect(records.first.date, DateTime(2026, 12, 25, 9, 5));
    });

    test('labels show the units the user entered', () {
      expect(record('Normal').measurementsLabel, '70.0 kg · 175.0 cm');
      expect(
        record('Normal', unit: UnitSystem.imperial).measurementsLabel,
        '154.3 lb · 5 ft 8.9 in',
      );
    });

    test('corrupt data is ignored instead of crashing', () async {
      SharedPreferences.setMockInitialValues({'bmi_history': 'not json'});
      expect(await HistoryStorage.load(), isEmpty);
    });

    test('clear removes everything', () async {
      await HistoryStorage.add(record('Normal'));
      await HistoryStorage.clear();
      expect(await HistoryStorage.load(), isEmpty);
    });
  });

  group('WeightGoal', () {
    final loss = WeightGoal(
      targetKg: 70,
      startKg: 80,
      createdAt: DateTime(2026),
    );
    final gain = WeightGoal(
      targetKg: 60,
      startKg: 50,
      createdAt: DateTime(2026),
    );

    test('progress when losing weight', () {
      expect(loss.progress(75), 0.5);
      expect(loss.progress(82), 0.0); // moved the wrong way
      expect(loss.progress(68), 1.0); // went past the target
      expect(loss.remainingKg(75), 5);
      expect(loss.isReached(70.05), isTrue);
      expect(loss.isReached(71), isFalse);
    });

    test('progress when gaining weight', () {
      expect(gain.progress(52.5), 0.25);
      expect(gain.remainingKg(52.5), 7.5);
      expect(gain.isReached(61), isTrue);
    });

    test('GoalStorage saves, loads and clears', () async {
      expect(await GoalStorage.load(), isNull);
      await GoalStorage.save(loss);
      final loaded = await GoalStorage.load();
      expect(loaded!.targetKg, 70);
      expect(loaded.startKg, 80);
      await GoalStorage.clear();
      expect(await GoalStorage.load(), isNull);
    });
  });
}
