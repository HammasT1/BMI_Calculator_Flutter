import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'bmi_calculator.dart';
import 'bmi_record.dart';
import 'category_style.dart';
import 'goal.dart';
import 'history_storage.dart';

class GoalScreen extends StatefulWidget {
  /// Units to show weights in.
  final UnitSystem unitSystem;

  const GoalScreen({super.key, required this.unitSystem});

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  final _targetController = TextEditingController();
  bool _loading = true;
  bool _editing = false;
  BMIRecord? _latest;
  WeightGoal? _goal;
  String? _error;

  bool get _imperial => widget.unitSystem == UnitSystem.imperial;
  String get _unit => _imperial ? 'lb' : 'kg';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final records = await HistoryStorage.load();
    final goal = await GoalStorage.load();
    if (!mounted) return;
    setState(() {
      _latest = records.isEmpty ? null : records.first;
      _goal = goal;
      _loading = false;
    });
  }

  double _toDisplay(double kg) => _imperial ? BMICalculator.kgToLb(kg) : kg;
  double _toKg(double value) => _imperial ? BMICalculator.lbToKg(value) : value;
  String _fmt(double kg) => '${_toDisplay(kg).toStringAsFixed(1)} $_unit';

  /// Weight (kg) that gives [bmi] at the latest height.
  double _weightForBmi(double bmi) {
    final m = _latest!.heightCm / 100;
    return bmi * m * m;
  }

  double _bmiForWeight(double kg) =>
      BMICalculator.calculateBMI(kg, _latest!.heightCm / 100);

  Future<void> _saveGoal() async {
    final value = double.tryParse(_targetController.text.trim());
    final current = _latest!.weightKg;
    String? error;
    if (value == null || value <= 0) {
      error = 'Enter a valid weight';
    } else {
      final targetBmi = _bmiForWeight(_toKg(value));
      if (targetBmi < 12 || targetBmi > 60) {
        error = 'That target is not realistic for your height';
      } else if ((_toKg(value) - current).abs() < 0.1) {
        error = 'You are already at this weight';
      }
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }

    final goal = WeightGoal(
      targetKg: _toKg(value!),
      startKg: current,
      createdAt: DateTime.now(),
    );
    await GoalStorage.save(goal);
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _goal = goal;
      _editing = false;
      _error = null;
    });
  }

  Future<void> _removeGoal() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove goal?'),
        content: const Text('Your target weight will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await GoalStorage.clear();
    if (mounted) setState(() => _goal = null);
  }

  void _startEditing() {
    _targetController.text =
        _goal == null ? '' : _toDisplay(_goal!.targetKg).toStringAsFixed(1);
    setState(() {
      _editing = true;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Weight Goal',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: AppTheme.appBarGradient(context),
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: AppTheme.backgroundGradient(context).reversed.toList(),
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _loading
            ? Center(child: CircularProgressIndicator(color: AppTheme.accent(context)))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _buildContent(),
              ),
      ),
    );
  }

  Widget _buildContent() {
    if (_latest == null) return _buildNoData();
    if (_goal == null || _editing) return _buildForm();
    return _buildProgress();
  }

  Widget _card(List<Widget> children) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }

  Widget _title(String text) => Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: AppTheme.accent(context),
        ),
      );

  Widget _buildNoData() {
    return _card([
      Icon(Icons.flag_outlined, size: 64, color: AppTheme.accent(context)),
      const SizedBox(height: 12),
      _title('Calculate your BMI first'),
      const SizedBox(height: 8),
      Text(
        'Your goal starts from your latest weight, so calculate your BMI once before setting a goal.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 20),
      _gradientButton('Calculate BMI', () => Navigator.pop(context)),
    ]);
  }

  Widget _buildForm() {
    final accent = AppTheme.accent(context);
    final healthyMin = _weightForBmi(18.5);
    final healthyMax = _weightForBmi(24.9);
    final typed = double.tryParse(_targetController.text.trim());
    final previewBmi = typed != null && typed > 0 ? _bmiForWeight(_toKg(typed)) : null;

    return _card([
      _title(_goal == null ? 'Set Your Goal' : 'Change Your Goal'),
      const SizedBox(height: 16),
      _infoRow('Current weight', _fmt(_latest!.weightKg)),
      _infoRow('Healthy range for your height',
          '${_toDisplay(healthyMin).toStringAsFixed(1)} – ${_fmt(healthyMax)}'),
      const SizedBox(height: 20),
      TextField(
        controller: _targetController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => setState(() => _error = null),
        decoration: InputDecoration(
          labelText: 'Target weight ($_unit)',
          labelStyle: TextStyle(color: accent),
          prefixIcon: Icon(Icons.flag, color: accent),
          errorText: _error,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: accent),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: accent, width: 2),
          ),
          filled: true,
          fillColor: accent.withValues(alpha: 0.05),
        ),
      ),
      if (previewBmi != null && previewBmi >= 12 && previewBmi <= 60) ...[
        const SizedBox(height: 12),
        _bmiChip('BMI at this weight', previewBmi),
      ],
      const SizedBox(height: 24),
      _gradientButton('Save Goal', _saveGoal),
      if (_goal != null) ...[
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => setState(() {
            _editing = false;
            _error = null;
          }),
          child: Text('Cancel', style: TextStyle(color: accent)),
        ),
      ],
    ]);
  }

  Widget _buildProgress() {
    final goal = _goal!;
    final current = _latest!.weightKg;
    final progress = goal.progress(current);
    final reached = goal.isReached(current);
    final remaining = goal.remainingKg(current);
    final change = (current - goal.startKg).abs();
    final accent = AppTheme.accent(context);
    final progressColor = reached ? categoryColor('Normal', dark: AppTheme.isDark(context)) : accent;

    return _card([
      _title(reached ? 'Goal reached! 🎉' : 'Your Progress'),
      const SizedBox(height: 24),
      Center(
        child: SizedBox(
          width: 160,
          height: 160,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 12,
                strokeCap: StrokeCap.round,
                color: progressColor,
                backgroundColor: accent.withValues(alpha: 0.15),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(progress * 100).round()}%',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: progressColor,
                      ),
                    ),
                    Text(
                      'complete',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 24),
      Text(
        reached
            ? 'You reached your target of ${_fmt(goal.targetKg)}.'
            : '${_fmt(remaining)} to go',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      ),
      if (change >= 0.1 && !reached) ...[
        const SizedBox(height: 4),
        Text(
          current < goal.startKg == goal.isLoss
              ? '${goal.isLoss ? 'Lost' : 'Gained'} ${_fmt(change)} so far'
              : 'Moved ${_fmt(change)} away from your goal',
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
      const SizedBox(height: 20),
      const Divider(),
      _infoRow('Start', _fmt(goal.startKg)),
      _infoRow('Now', _fmt(current)),
      _infoRow('Target', _fmt(goal.targetKg)),
      const SizedBox(height: 12),
      _bmiChip('BMI at target', _bmiForWeight(goal.targetKg)),
      const SizedBox(height: 16),
      Text(
        'Progress updates each time you calculate your BMI.',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 20),
      _gradientButton(reached ? 'Set New Goal' : 'Change Goal', _startEditing),
      const SizedBox(height: 8),
      TextButton(
        onPressed: _removeGoal,
        child: const Text('Remove goal', style: TextStyle(color: Colors.red)),
      ),
    ]);
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _bmiChip(String label, double bmi) {
    final dark = AppTheme.isDark(context);
    final category = BMICalculator.getBMICategory(bmi);
    final color = categoryColor(category, dark: dark);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            '${bmi.toStringAsFixed(1)} · $category',
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _gradientButton(String label, VoidCallback onPressed) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.teal, Colors.tealAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withValues(alpha: 0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
