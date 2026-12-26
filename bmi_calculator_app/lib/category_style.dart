import 'package:flutter/material.dart';

/// Colour that represents a BMI category.
/// Dark mode uses lighter shades so the colour stays readable on dark cards.
Color categoryColor(String category, {bool dark = false}) {
  switch (category) {
    case 'Underweight':
      return dark ? Colors.blue.shade300 : Colors.blue.shade700;
    case 'Normal':
      return dark ? Colors.green.shade400 : Colors.green.shade700;
    case 'Overweight':
      return dark ? Colors.orange.shade400 : Colors.orange.shade800;
    case 'Obese':
      return dark ? Colors.red.shade300 : Colors.red.shade700;
    default:
      return dark ? Colors.teal.shade200 : Colors.teal;
  }
}

/// Text colour to use on top of [categoryColor].
Color onCategoryColor({bool dark = false}) =>
    dark ? Colors.black87 : Colors.white;
