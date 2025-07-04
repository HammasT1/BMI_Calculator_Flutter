class BMICalculator {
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