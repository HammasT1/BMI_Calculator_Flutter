import 'package:bmi_calculator_app/app_theme.dart';
import 'package:bmi_calculator_app/bmi_result_screen.dart';
import 'package:bmi_calculator_app/history_storage.dart';
import 'package:bmi_calculator_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    themeController.value = ThemeMode.system;
  });

  Future<void> startApp(WidgetTester tester) async {
    await tester.pumpWidget(const BMICalculatorApp());
    await tester.pumpAndSettle();
  }

  testWidgets('Calculate button is enabled', (tester) async {
    await startApp(tester);
    final button = tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text('Calculate BMI'),
        matching: find.byType(ElevatedButton),
      ),
    );
    expect(button.onPressed, isNotNull);
  });

  testWidgets('empty input shows an error', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Calculate BMI'));
    await tester.pump();
    expect(find.text('Please enter valid weight and height'), findsOneWidget);
  });

  testWidgets('metric calculation shows the result and saves it', (
    tester,
  ) async {
    await startApp(tester);
    await tester.enterText(find.byType(TextField).at(0), '70');
    await tester.enterText(find.byType(TextField).at(1), '175');
    await tester.tap(find.text('Calculate BMI'));
    await tester.pumpAndSettle();

    expect(find.text('22.9'), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);
    expect((await HistoryStorage.load()).single.bmi, closeTo(22.86, 0.01));

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Enter Your Details'), findsOneWidget);
  });

  testWidgets('imperial calculation converts units', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Imperial'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '154');
    await tester.enterText(find.byType(TextField).at(1), '5');
    await tester.enterText(find.byType(TextField).at(2), '9');
    await tester.tap(find.text('Calculate BMI'));
    await tester.pumpAndSettle();
    expect(find.text('22.7'), findsOneWidget);
  });

  testWidgets('pressing Back does not shrink the result card', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: BMIResultScreen(bmi: 22.9, category: 'Normal')),
    );
    await tester.pumpAndSettle();
    // getRect includes scale transforms, unlike getSize.
    final cardRect = tester.getRect(find.byType(Card));

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Back')),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getRect(find.byType(Card)), cardRect);
    }
    await gesture.cancel();
  });

  testWidgets('pressing Calculate does not fade the input card', (
    tester,
  ) async {
    await startApp(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Calculate BMI')),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      final fade = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.text('Enter Your Details'),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, 1.0);
    }
    await gesture.cancel();
  });

  testWidgets('small screen with keyboard open does not overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(640, 960); // 320 x 480 dp
    tester.view.devicePixelRatio = 2.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: 500); // keyboard
    addTearDown(tester.view.reset);

    await startApp(tester);
    expect(tester.takeException(), isNull);

    // The button can still be scrolled to and used.
    await tester.ensureVisible(find.text('Calculate BMI'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calculate BMI'));
    await tester.pump();
    expect(find.text('Please enter valid weight and height'), findsOneWidget);
  });

  testWidgets('app bar title and icons do not overlap on a 360dp phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(720, 1520);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await startApp(tester);
    expect(tester.takeException(), isNull);
    final title = tester.getRect(find.text('BMI Calculator'));
    final firstIcon = tester.getRect(find.byTooltip('Theme'));
    expect(title.right, lessThanOrEqualTo(firstIcon.left));
    expect(find.byTooltip('Reminders'), findsOneWidget);
  });
}
