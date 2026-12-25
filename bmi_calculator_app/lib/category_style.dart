import 'package:flutter/material.dart';

/// Colour that represents a BMI category.
Color categoryColor(String category) {
  switch (category) {
    case 'Underweight':
      return Colors.blue.shade700;
    case 'Normal':
      return Colors.green.shade700;
    case 'Overweight':
      return Colors.orange.shade800;
    case 'Obese':
      return Colors.red.shade700;
    default:
      return Colors.teal;
  }
}
