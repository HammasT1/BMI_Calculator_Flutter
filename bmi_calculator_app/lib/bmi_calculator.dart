enum UnitSystem { metric, imperial }

class BMICalculator {
  static const double kgPerLb = 0.45359237;
  static const double cmPerInch = 2.54;

  static double lbToKg(double lb) => lb * kgPerLb;
  static double kgToLb(double kg) => kg / kgPerLb;

  static double feetInchesToCm(double feet, double inches) =>
      (feet * 12 + inches) * cmPerInch;

  /// Returns (feet, inches) for a height in cm, with inches rounded to 1 decimal.
  static (int, double) cmToFeetInches(double cm) {
    final totalInches = cm / cmPerInch;
    var feet = totalInches ~/ 12;
    var inches = double.parse((totalInches - feet * 12).toStringAsFixed(1));
    if (inches >= 12) {
      feet += 1;
      inches = 0;
    }
    return (feet, inches);
  }

  static double calculateBMI(double weight, double height) {
    // BMI = weight (kg) / (height (m) * height (m))
    return weight / (height * height);
  }

  static String getBMICategory(double bmi) {
    if (bmi < 18.5) {
      return 'Underweight';
    } else if (bmi >= 18.5 && bmi < 25) {
      return 'Normal';
    } else if (bmi >= 25 && bmi < 30) {
      return 'Overweight';
    } else {
      return 'Obese';
    }
  }
}
