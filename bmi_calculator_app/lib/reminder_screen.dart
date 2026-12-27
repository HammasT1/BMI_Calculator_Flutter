import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'reminder.dart';
import 'scrollable_centered.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  static const _dayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _dayLong = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  ReminderSettings? _settings;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    ReminderStorage.load().then((s) {
      if (mounted) setState(() => _settings = s);
    });
  }

  /// Saves [next] and schedules or cancels the notification to match.
  Future<void> _apply(ReminderSettings next) async {
    setState(() {
      _settings = next;
      _busy = true;
    });
    try {
      if (next.enabled) {
        await reminderScheduler.schedule(next);
      } else {
        await reminderScheduler.cancel();
      }
      await ReminderStorage.save(next);
    } catch (e) {
      _showMessage('Could not update the reminder. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggle(bool on) async {
    final current = _settings!;
    if (on) {
      setState(() => _busy = true);
      final allowed = await reminderScheduler.requestPermission();
      if (!mounted) return;
      setState(() => _busy = false);
      if (!allowed) {
        _showMessage(
          'Notifications are blocked. Allow them for this app in Settings.',
        );
        return;
      }
    }
    await _apply(current.copyWith(enabled: on));
    if (on && mounted) {
      _showMessage('Reminder set for ${_summary(_settings!)}');
    }
  }

  Future<void> _pickTime() async {
    final s = _settings!;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: s.hour, minute: s.minute),
    );
    if (picked != null) {
      await _apply(s.copyWith(hour: picked.hour, minute: picked.minute));
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  String _time(ReminderSettings s) =>
      TimeOfDay(hour: s.hour, minute: s.minute).format(context);

  String _summary(ReminderSettings s) =>
      'every ${_dayLong[s.weekday - 1]} at ${_time(s)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Reminders',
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
        child: _settings == null
            ? Center(
                child: CircularProgressIndicator(
                  color: AppTheme.accent(context),
                ),
              )
            : ScrollableCentered(_buildCard(_settings!)),
      ),
    );
  }

  Widget _buildCard(ReminderSettings s) {
    final accent = AppTheme.accent(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final supported = reminderScheduler.isSupported;

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              s.enabled ? Icons.notifications_active : Icons.notifications_none,
              size: 56,
              color: accent,
            ),
            const SizedBox(height: 8),
            Text(
              'Weekly Weigh-in',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: accent,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Weighing in on the same day and time each week gives the most reliable progress.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted),
            ),
            const SizedBox(height: 16),
            if (!supported)
              Text(
                'Reminders are available on Android and iOS.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontStyle: FontStyle.italic),
              )
            else ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Remind me every week'),
                value: s.enabled,
                activeThumbColor: Colors.white,
                activeTrackColor: Colors.teal,
                onChanged: _busy ? null : _toggle,
              ),
              const Divider(),
              const SizedBox(height: 8),
              Text('Day', style: TextStyle(color: muted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (var day = 1; day <= 7; day++)
                    ChoiceChip(
                      label: Text(_dayShort[day - 1]),
                      selected: s.weekday == day,
                      showCheckmark: false,
                      selectedColor: Colors.teal,
                      labelStyle: TextStyle(
                        color: s.weekday == day ? Colors.white : null,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: _busy
                          ? null
                          : (_) => _apply(s.copyWith(weekday: day)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.schedule, color: accent),
                title: const Text('Time'),
                trailing: Text(
                  _time(s),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: accent,
                  ),
                ),
                onTap: _busy ? null : _pickTime,
              ),
              const SizedBox(height: 8),
              Text(
                s.enabled
                    ? 'You will be reminded ${_summary(s)}.'
                    : 'Reminder is off.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
