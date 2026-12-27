import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'bmi_record.dart';
import 'category_style.dart';
import 'goal.dart';
import 'history_storage.dart';
import 'progress_chart.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<BMIRecord>? _records;
  WeightGoal? _goal;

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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final records = await HistoryStorage.load();
    final goal = await GoalStorage.load();
    if (mounted) {
      setState(() {
        _records = records;
        _goal = goal;
      });
    }
  }

  String _formatDate(DateTime d) {
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.day} ${_months[d.month - 1]} ${d.year}, $hh:$mm';
  }

  void _delete(int index) {
    final removed = _records![index];
    setState(() => _records!.removeAt(index));
    HistoryStorage.replaceAll(_records!);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Result deleted'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () {
              setState(() => _records!.insert(index, removed));
              HistoryStorage.replaceAll(_records!);
            },
          ),
        ),
      );
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text('This deletes all saved BMI results.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await HistoryStorage.clear();
      if (mounted) setState(() => _records = []);
    }
  }

  @override
  Widget build(BuildContext context) {
    final records = _records;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'History',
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
        actions: [
          const ThemeModeButton(),
          if (records != null && records.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Clear history',
              onPressed: _confirmClear,
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: AppTheme.backgroundGradient(context).reversed.toList(),
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: records == null
            ? Center(
                child: CircularProgressIndicator(
                  color: AppTheme.accent(context),
                ),
              )
            : records.isEmpty
            ? _buildEmpty()
            : _buildList(records),
      ),
    );
  }

  Widget _buildEmpty() {
    final accent = AppTheme.accent(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.history, size: 72, color: accent.withValues(alpha: 0.6)),
          const SizedBox(height: 12),
          Text(
            'No results yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: accent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Your BMI calculations will appear here.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<BMIRecord> records) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      // First item is the progress chart, then one card per result.
      itemCount: records.length + 1,
      itemBuilder: (context, item) {
        if (item == 0) {
          return ProgressChart(records: records, goal: _goal);
        }
        final index = item - 1;
        final record = records[index];
        final color = categoryColor(
          record.category,
          dark: AppTheme.isDark(context),
        );
        return Dismissible(
          key: ObjectKey(record),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => _delete(index),
          background: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.only(right: 24),
            alignment: Alignment.centerRight,
            decoration: BoxDecoration(
              color: Colors.red.shade400,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          child: Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.15),
                  border: Border.all(color: color, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  record.bmi.toStringAsFixed(1),
                  style: TextStyle(fontWeight: FontWeight.bold, color: color),
                ),
              ),
              title: Text(
                record.category,
                style: TextStyle(fontWeight: FontWeight.w600, color: color),
              ),
              subtitle: Text(
                '${record.measurementsLabel}\n${_formatDate(record.date)}',
              ),
              isThreeLine: true,
            ),
          ),
        );
      },
    );
  }
}
