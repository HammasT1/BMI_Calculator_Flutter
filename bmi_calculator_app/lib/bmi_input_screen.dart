import 'package:bmi_calculator_app/bmi_result_screen.dart';
import 'package:flutter/material.dart';
import 'bmi_calculator.dart';
import 'bmi_record.dart';
import 'history_screen.dart';
import 'history_storage.dart';

class BMIInputScreen extends StatefulWidget {
  const BMIInputScreen({super.key});

  @override
  _BMIInputScreenState createState() => _BMIInputScreenState();
}

class _BMIInputScreenState extends State<BMIInputScreen> with SingleTickerProviderStateMixin {
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _feetController = TextEditingController();
  final _inchesController = TextEditingController();
  UnitSystem _unitSystem = UnitSystem.metric;
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _feetController.dispose();
    _inchesController.dispose();
    _controller.dispose();
    super.dispose();
  }

  String _format(double value) {
    final rounded = double.parse(value.toStringAsFixed(1));
    return rounded == rounded.roundToDouble()
        ? rounded.toInt().toString()
        : rounded.toString();
  }

  /// Switches units and converts any values already entered.
  void _switchUnits(UnitSystem newSystem) {
    if (newSystem == _unitSystem) return;

    final weight = double.tryParse(_weightController.text);
    if (weight != null) {
      _weightController.text = _format(newSystem == UnitSystem.imperial
          ? BMICalculator.kgToLb(weight)
          : BMICalculator.lbToKg(weight));
    }

    if (newSystem == UnitSystem.imperial) {
      final cm = double.tryParse(_heightController.text);
      if (cm != null) {
        final (feet, inches) = BMICalculator.cmToFeetInches(cm);
        _feetController.text = feet.toString();
        _inchesController.text = _format(inches);
      } else {
        _feetController.clear();
        _inchesController.clear();
      }
    } else {
      final cm = _heightInCm();
      if (cm != null) {
        _heightController.text = _format(cm);
      } else {
        _heightController.clear();
      }
    }

    setState(() => _unitSystem = newSystem);
  }

  double? _weightInKg() {
    final weight = double.tryParse(_weightController.text);
    if (weight == null) return null;
    return _unitSystem == UnitSystem.metric ? weight : BMICalculator.lbToKg(weight);
  }

  double? _heightInCm() {
    if (_unitSystem == UnitSystem.metric) {
      return double.tryParse(_heightController.text);
    }
    final feet = double.tryParse(_feetController.text);
    // Inches are optional, e.g. exactly 6 ft.
    final inches = _inchesController.text.trim().isEmpty
        ? 0.0
        : double.tryParse(_inchesController.text);
    if (feet == null || inches == null || inches < 0 || inches >= 12) return null;
    return BMICalculator.feetInchesToCm(feet, inches);
  }

  InputDecoration _inputDecoration(String label, IconData? icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.teal),
      prefixIcon: icon == null ? null : Icon(icon, color: Colors.teal),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.teal),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.teal),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.teal, width: 2),
      ),
      filled: true,
      fillColor: Colors.teal.withOpacity(0.05),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
    );
  }

  Widget _buildUnitToggle() {
    return SegmentedButton<UnitSystem>(
      segments: const [
        ButtonSegment(value: UnitSystem.metric, label: Text('Metric')),
        ButtonSegment(value: UnitSystem.imperial, label: Text('Imperial')),
      ],
      selected: {_unitSystem},
      showSelectedIcon: false,
      onSelectionChanged: (selection) => _switchUnits(selection.first),
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: Colors.teal,
        selectedForegroundColor: Colors.white,
        foregroundColor: Colors.teal,
        side: const BorderSide(color: Colors.teal),
      ),
    );
  }

  Widget _buildHeightInput() {
    if (_unitSystem == UnitSystem.metric) {
      return TextField(
        controller: _heightController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: _inputDecoration('Height (cm)', Icons.height),
      );
    }
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _feetController,
            keyboardType: TextInputType.number,
            decoration: _inputDecoration('Height (ft)', Icons.height),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: _inchesController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: _inputDecoration('in', null),
          ),
        ),
      ],
    );
  }

  void _calculateBMI() {
    final weight = _weightInKg();
    final height = _heightInCm();

    if (weight != null && weight > 0 && height != null && height > 0) {
      final bmi = BMICalculator.calculateBMI(weight, height / 100); // Convert cm to meters
      final category = BMICalculator.getBMICategory(bmi);
      HistoryStorage.add(BMIRecord(
        bmi: bmi,
        category: category,
        weightKg: weight,
        heightCm: height,
        unitSystem: _unitSystem,
        date: DateTime.now(),
      ));
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BMIResultScreen(bmi: bmi, category: category),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid weight and height'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'BMI Calculator',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            tooltip: 'History',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HistoryScreen()),
            ),
          ),
        ],
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.teal, Colors.tealAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.tealAccent, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Center(
              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Enter Your Details',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          color: Colors.teal,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildUnitToggle(),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _weightController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: _inputDecoration(
                          _unitSystem == UnitSystem.metric ? 'Weight (kg)' : 'Weight (lb)',
                          Icons.fitness_center,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildHeightInput(),
                      const SizedBox(height: 32),
                      GestureDetector(
                        onTapDown: (_) {
                          _controller.reverse();
                        },
                        onTapUp: (_) {
                          _controller.forward();
                          _calculateBMI();
                        },
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 1.0, end: 0.95).animate(
                            CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Colors.teal, Colors.tealAccent],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.teal.withOpacity(0.4),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: null, // Handled by GestureDetector
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                              ),
                              child: const Text(
                                'Calculate BMI',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}