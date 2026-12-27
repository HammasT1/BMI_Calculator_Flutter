import 'package:bmi_calculator_app/bmi_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('calculateBMI', () {
    test('uses kg / m²', () {
      expect(BMICalculator.calculateBMI(70, 1.75), closeTo(22.86, 0.01));
    });
  });

  group('getBMICategory', () {
    test('category boundaries', () {
      expect(BMICalculator.getBMICategory(18.4), 'Underweight');
      expect(BMICalculator.getBMICategory(18.5), 'Normal');
      expect(BMICalculator.getBMICategory(24.9), 'Normal');
      expect(BMICalculator.getBMICategory(25), 'Overweight');
      expect(BMICalculator.getBMICategory(29.9), 'Overweight');
      expect(BMICalculator.getBMICategory(30), 'Obese');
    });
  });

  group('unit conversions', () {
    test('pounds and kilograms', () {
      expect(BMICalculator.lbToKg(154.32), closeTo(70.0, 0.01));
      expect(BMICalculator.kgToLb(70), closeTo(154.32, 0.01));
    });

    test('feet/inches to cm', () {
      expect(BMICalculator.feetInchesToCm(5, 9), closeTo(175.26, 0.001));
      expect(BMICalculator.feetInchesToCm(6, 0), closeTo(182.88, 0.001));
    });

    test('cm to feet/inches, rolling 12 in over to the next foot', () {
      expect(BMICalculator.cmToFeetInches(175), (5, 8.9));
      expect(BMICalculator.cmToFeetInches(182.8), (6, 0.0));
    });

    test('imperial BMI matches metric BMI', () {
      final bmi = BMICalculator.calculateBMI(
        BMICalculator.lbToKg(154),
        BMICalculator.feetInchesToCm(5, 9) / 100,
      );
      expect(bmi, closeTo(22.7, 0.05));
    });
  });
}
