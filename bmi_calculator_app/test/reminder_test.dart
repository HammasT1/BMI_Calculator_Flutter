import 'package:bmi_calculator_app/reminder.dart';
import 'package:bmi_calculator_app/reminder_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records calls instead of showing real notifications.
class FakeScheduler implements ReminderScheduler {
  bool supported = true;
  bool allow = true;
  ReminderSettings? scheduled;
  int cancels = 0;

  @override
  bool get isSupported => supported;

  @override
  Future<bool> requestPermission() async => allow;

  @override
  Future<void> schedule(ReminderSettings settings) async =>
      scheduled = settings;

  @override
  Future<void> cancel() async {
    scheduled = null;
    cancels++;
  }
}

void main() {
  late FakeScheduler fake;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    fake = FakeScheduler();
    reminderScheduler = fake;
  });

  group('ReminderSettings.nextAfter', () {
    // 2026-12-23 is a Wednesday.
    final wedNoon = DateTime(2026, 12, 23, 12, 0);

    test('later this week', () {
      const s = ReminderSettings(weekday: DateTime.friday, hour: 8);
      expect(s.nextAfter(wedNoon), DateTime(2026, 12, 25, 8, 0));
    });

    test('same day, time still ahead', () {
      const s = ReminderSettings(weekday: DateTime.wednesday, hour: 18);
      expect(s.nextAfter(wedNoon), DateTime(2026, 12, 23, 18, 0));
    });

    test('same day, time already passed -> next week', () {
      const s = ReminderSettings(weekday: DateTime.wednesday, hour: 8);
      expect(s.nextAfter(wedNoon), DateTime(2026, 12, 30, 8, 0));
    });

    test('earlier weekday -> next week, across the year end', () {
      const s = ReminderSettings(weekday: DateTime.monday, hour: 7, minute: 30);
      expect(s.nextAfter(wedNoon), DateTime(2026, 12, 28, 7, 30));
      expect(s.nextAfter(DateTime(2026, 12, 29)), DateTime(2027, 1, 4, 7, 30));
    });
  });

  test('ReminderStorage defaults and round trip', () async {
    final d = await ReminderStorage.load();
    expect(d.enabled, isFalse);
    expect(d.weekday, DateTime.monday);
    expect((d.hour, d.minute), (8, 0));

    await ReminderStorage.save(
      const ReminderSettings(enabled: true, weekday: 5, hour: 19, minute: 15),
    );
    final s = await ReminderStorage.load();
    expect((s.enabled, s.weekday, s.hour, s.minute), (true, 5, 19, 15));
  });

  Future<void> openScreen(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: ReminderScreen()));
    await tester.pumpAndSettle();
  }

  testWidgets('turning on schedules, changing day reschedules, off cancels', (
    tester,
  ) async {
    await openScreen(tester);
    expect(find.text('Reminder is off.'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(fake.scheduled?.weekday, DateTime.monday);
    expect(
      find.text('You will be reminded every Monday at 8:00 AM.'),
      findsOneWidget,
    );
    expect((await ReminderStorage.load()).enabled, isTrue);

    await tester.tap(find.text('Fri'));
    await tester.pumpAndSettle();
    expect(fake.scheduled?.weekday, DateTime.friday);
    expect((await ReminderStorage.load()).weekday, DateTime.friday);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(fake.scheduled, isNull);
    expect(fake.cancels, greaterThan(0));
    expect((await ReminderStorage.load()).enabled, isFalse);
  });

  testWidgets('permission denied keeps the reminder off', (tester) async {
    fake.allow = false;
    await openScreen(tester);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(fake.scheduled, isNull);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(find.textContaining('Notifications are blocked'), findsOneWidget);
    expect((await ReminderStorage.load()).enabled, isFalse);
  });

  testWidgets('changing the time while on reschedules', (tester) async {
    SharedPreferences.setMockInitialValues({'reminder_enabled': true});
    await openScreen(tester);
    await tester.tap(find.text('Time'));
    await tester.pumpAndSettle();
    // Switch the time picker to text input and type 7:45 PM.
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '7');
    await tester.enterText(find.byType(TextField).at(1), '45');
    await tester.tap(find.text('PM'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect((fake.scheduled?.hour, fake.scheduled?.minute), (19, 45));
    expect(find.text('7:45 PM'), findsOneWidget);
  });

  testWidgets('unsupported platform shows a message instead of controls', (
    tester,
  ) async {
    fake.supported = false;
    await openScreen(tester);
    expect(
      find.text('Reminders are available on Android and iOS.'),
      findsOneWidget,
    );
    expect(find.byType(Switch), findsNothing);
  });
}
