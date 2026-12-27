import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'bmi_calculator.dart';
import 'bmi_record.dart';
import 'category_style.dart';
import 'goal.dart';

enum ChartMetric { bmi, weight }

/// Line chart of BMI or weight over time, built from saved history.
class ProgressChart extends StatefulWidget {
  /// Saved results, newest first (as stored).
  final List<BMIRecord> records;

  /// Shown as a target line on the weight chart, if set.
  final WeightGoal? goal;

  const ProgressChart({super.key, required this.records, this.goal});

  @override
  State<ProgressChart> createState() => _ProgressChartState();
}

class _ProgressChartState extends State<ProgressChart> {
  ChartMetric _metric = ChartMetric.bmi;

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const _healthyMin = 18.5;
  static const _healthyMax = 25.0;

  /// Oldest first, for plotting left to right.
  List<BMIRecord> get _points => widget.records.reversed.toList();

  /// Weights use the units of the latest result.
  bool get _imperial =>
      widget.records.isNotEmpty &&
      widget.records.first.unitSystem == UnitSystem.imperial;

  String get _weightUnit => _imperial ? 'lb' : 'kg';

  double _weight(double kg) => _imperial ? BMICalculator.kgToLb(kg) : kg;

  double _value(BMIRecord r) =>
      _metric == ChartMetric.bmi ? r.bmi : _weight(r.weightKg);

  String _date(DateTime d) => '${d.day} ${_months[d.month - 1]}';

  /// X position: days since the first result, so spacing matches real time.
  double _x(DateTime d, DateTime first) =>
      d.difference(first).inMinutes / (60 * 24);

  @override
  Widget build(BuildContext context) {
    final accent = AppTheme.accent(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Progress',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: accent,
                    ),
                  ),
                ),
                SegmentedButton<ChartMetric>(
                  segments: [
                    const ButtonSegment(
                      value: ChartMetric.bmi,
                      label: Text('BMI'),
                    ),
                    ButtonSegment(
                      value: ChartMetric.weight,
                      label: Text('Weight'),
                    ),
                  ],
                  selected: {_metric},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => setState(() => _metric = s.first),
                  style: SegmentedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    selectedBackgroundColor: Colors.teal,
                    selectedForegroundColor: Colors.white,
                    foregroundColor: accent,
                    side: BorderSide(color: accent),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (widget.records.length < 2)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'Calculate your BMI at least twice to see your progress chart.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted),
                ),
              )
            else ...[
              SizedBox(height: 220, child: _buildChart(context)),
              const SizedBox(height: 12),
              _buildSummary(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChart(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final accent = AppTheme.accent(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final points = _points;
    final first = points.first.date;

    final spots = [
      for (final r in points) FlSpot(_x(r.date, first), _value(r)),
    ];

    // X range; if every result has the same time, spread them a little.
    final minX = spots.first.x;
    var maxX = spots.last.x;
    if (maxX - minX < 0.01) maxX = minX + 1;

    // Y range covers the data and the goal line, with some padding.
    final goalY = _metric == ChartMetric.weight && widget.goal != null
        ? _weight(widget.goal!.targetKg)
        : null;
    final ys = [...spots.map((s) => s.y), ?goalY];
    var minY = ys.reduce(min);
    var maxY = ys.reduce(max);
    final pad = max(
      (maxY - minY) * 0.15,
      _metric == ChartMetric.bmi ? 1.0 : 2.0,
    );
    minY = (minY - pad).floorToDouble();
    maxY = (maxY + pad).ceilToDouble();
    final yInterval = _niceInterval((maxY - minY) / 4);

    final labelStyle = TextStyle(fontSize: 11, color: muted);
    final gridColor = muted.withValues(alpha: 0.15);

    return LineChart(
      LineChartData(
        minX: minX,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
        // Clip top/bottom (healthy band, padded range) but not the sides,
        // so the first and last dots aren't cut in half.
        clipData: const FlClipData(
          top: true,
          bottom: true,
          left: false,
          right: false,
        ),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: yInterval,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: gridColor, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        // Healthy BMI band (18.5 – 25).
        rangeAnnotations: RangeAnnotations(
          horizontalRangeAnnotations: [
            if (_metric == ChartMetric.bmi)
              HorizontalRangeAnnotation(
                y1: _healthyMin,
                y2: _healthyMax,
                color: categoryColor(
                  'Normal',
                  dark: dark,
                ).withValues(alpha: 0.12),
              ),
          ],
        ),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            if (goalY != null)
              HorizontalLine(
                y: goalY,
                color: categoryColor('Normal', dark: dark),
                strokeWidth: 2,
                dashArray: [6, 4],
                label: HorizontalLineLabel(
                  show: true,
                  alignment: Alignment.topRight,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: categoryColor('Normal', dark: dark),
                  ),
                  labelResolver: (_) => 'Goal',
                ),
              ),
          ],
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: yInterval,
              getTitlesWidget: (value, meta) {
                // Skip the padded edges so labels don't crowd.
                if (value == meta.min || value == meta.max) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  child: Text(meta.formattedValue, style: labelStyle),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: (maxX - minX) / 3,
              getTitlesWidget: (value, meta) {
                final date = first.add(
                  Duration(minutes: (value * 24 * 60).round()),
                );
                return SideTitleWidget(
                  meta: meta,
                  fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                  child: Text(_date(date), style: labelStyle),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipColor: (_) =>
                dark ? const Color(0xFF2C2C2C) : Colors.teal.shade700,
            getTooltipItems: (touched) => [
              for (final spot in touched)
                LineTooltipItem(
                  '${_formatValue(spot.y)}\n',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  children: [
                    TextSpan(
                      text: _date(points[spot.spotIndex].date),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.normal,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: spots.length > 2,
            curveSmoothness: 0.2,
            preventCurveOverShooting: true,
            color: accent,
            barWidth: 3,
            isStrokeCapRound: true,
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  accent.withValues(alpha: 0.25),
                  accent.withValues(alpha: 0.0),
                ],
              ),
            ),
            // Each dot shows its BMI category colour.
            dotData: FlDotData(
              getDotPainter: (spot, _, _, index) => FlDotCirclePainter(
                radius: 4.5,
                color: categoryColor(points[index].category, dark: dark),
                strokeWidth: 2,
                strokeColor: Theme.of(context).cardColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    final points = _points;
    final firstValue = _value(points.first);
    final lastValue = _value(points.last);
    final change = lastValue - firstValue;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    final String changeText;
    if (change.abs() < 0.05) {
      changeText = 'No change';
    } else {
      final sign = change > 0 ? '+' : '−';
      changeText = '$sign${_formatValue(change.abs())}';
    }

    return Row(
      children: [
        Icon(
          change.abs() < 0.05
              ? Icons.trending_flat
              : change > 0
              ? Icons.trending_up
              : Icons.trending_down,
          color: AppTheme.accent(context),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: changeText,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: ' since ${_date(points.first.date)}',
                  style: TextStyle(color: muted),
                ),
              ],
            ),
          ),
        ),
        Text(
          '${points.length} results',
          style: TextStyle(color: muted, fontSize: 12),
        ),
      ],
    );
  }

  String _formatValue(double v) => _metric == ChartMetric.bmi
      ? v.toStringAsFixed(1)
      : '${v.toStringAsFixed(1)} $_weightUnit';

  /// Rounds a raw step to 1, 2, 5, 10, 20, 50 ... so axis labels are tidy.
  static double _niceInterval(double raw) {
    if (raw <= 0) return 1;
    final magnitude = pow(10, (log(raw) / ln10).floor()).toDouble();
    final n = raw / magnitude;
    final nice = n <= 1
        ? 1
        : n <= 2
        ? 2
        : n <= 5
        ? 5
        : 10;
    return nice * magnitude;
  }
}
