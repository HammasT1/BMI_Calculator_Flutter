import 'bmi_calculator.dart';

/// One saved BMI calculation.
class BMIRecord {
  final double bmi;
  final String category;
  final double weightKg;
  final double heightCm;
  final UnitSystem unitSystem;
  final DateTime date;

  const BMIRecord({
    required this.bmi,
    required this.category,
    required this.weightKg,
    required this.heightCm,
    required this.unitSystem,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'bmi': bmi,
        'category': category,
        'weightKg': weightKg,
        'heightCm': heightCm,
        'unitSystem': unitSystem.name,
        'date': date.toIso8601String(),
      };

  factory BMIRecord.fromJson(Map<String, dynamic> json) => BMIRecord(
        bmi: (json['bmi'] as num).toDouble(),
        category: json['category'] as String,
        weightKg: (json['weightKg'] as num).toDouble(),
        heightCm: (json['heightCm'] as num).toDouble(),
        unitSystem: UnitSystem.values.firstWhere(
          (u) => u.name == json['unitSystem'],
          orElse: () => UnitSystem.metric,
        ),
        date: DateTime.parse(json['date'] as String),
      );

  /// Weight and height in the units the user entered them in.
  String get measurementsLabel {
    if (unitSystem == UnitSystem.imperial) {
      final lb = BMICalculator.kgToLb(weightKg).toStringAsFixed(1);
      final (feet, inches) = BMICalculator.cmToFeetInches(heightCm);
      return '$lb lb · $feet ft ${inches.toStringAsFixed(1)} in';
    }
    return '${weightKg.toStringAsFixed(1)} kg · ${heightCm.toStringAsFixed(1)} cm';
  }
}
