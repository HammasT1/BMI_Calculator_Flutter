<div align="center">

<img src="docs/assets/banner.svg" alt="BMI Calculator — calculate, track and reach a healthy weight" width="100%">

<br>

[![Build APK](https://github.com/HammasT1/BMI_Calculator_Flutter/actions/workflows/build-apk.yml/badge.svg)](https://github.com/HammasT1/BMI_Calculator_Flutter/actions/workflows/build-apk.yml)
[![Latest release](https://img.shields.io/github/v/release/HammasT1/BMI_Calculator_Flutter?style=for-the-badge&color=009688&labelColor=004D40&logo=github)](https://github.com/HammasT1/BMI_Calculator_Flutter/releases/latest)
[![Flutter](https://img.shields.io/badge/Flutter-3.47-009688?style=for-the-badge&logo=flutter&logoColor=white&labelColor=004D40)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.8+-26A69A?style=for-the-badge&logo=dart&logoColor=white&labelColor=004D40)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android-1DE9B6?style=for-the-badge&logo=android&logoColor=white&labelColor=004D40)](#-download)
[![Tests](https://img.shields.io/badge/Tests-37%20passing-43A047?style=for-the-badge&labelColor=004D40)](#-tests)

**A clean, colourful Flutter app that calculates your Body Mass Index, keeps your history,<br>charts your progress and reminds you to weigh in, in light or dark mode.**

[**⬇ Download the APK**](https://github.com/HammasT1/BMI_Calculator_Flutter/releases/latest) ·
[Features](#-features) ·
[Screenshots](#-screenshots) ·
[Getting started](#-getting-started) ·
[Project structure](#-project-structure)

</div>

---

## ✨ Features

<table>
<tr>
<td width="50%" valign="top">

### 📏 Metric & imperial
Switch between **kg / cm** and **lb / ft + in**. Values you've already typed convert automatically.

### 🎨 Colour-coded results
Each result takes its category colour: **🔵 Underweight**, **🟢 Normal**, **🟠 Overweight** or **🔴 Obese**.

### 🕘 History
Every result is saved with its date, weight and height. Swipe to delete (with **undo**) or clear everything.

### 📈 Progress chart
See your **BMI** or **weight** over time, with the healthy BMI range shaded and your goal drawn as a target line.

</td>
<td width="50%" valign="top">

### 🎯 Weight goal
Set a target weight and follow a **progress ring**, how much is left, and the BMI you'll have at your target.

### 🔔 Weekly reminders
Choose a day and time and get a notification to weigh in. Reminders still fire after the phone restarts.

### 🌗 Light & dark mode
Follows your phone's setting, or choose **Light** or **Dark** yourself. Your choice is remembered.

### ✅ Tested & built automatically
37 automated tests, plus a GitHub Actions workflow that builds and releases the APK on every version tag.

</td>
</tr>
</table>

---

## 📱 Screenshots

<div align="center">

<table>
<tr>
<td align="center"><img src="docs/screenshots/input.png" width="190" alt="Input screen"><br><sub><b>Enter your details</b></sub></td>
<td align="center"><img src="docs/screenshots/result.png" width="190" alt="Result screen"><br><sub><b>Colour-coded result</b></sub></td>
<td align="center"><img src="docs/screenshots/history.png" width="190" alt="History with progress chart"><br><sub><b>History & progress chart</b></sub></td>
<td align="center"><img src="docs/screenshots/goal.png" width="190" alt="Weight goal screen"><br><sub><b>Weight goal</b></sub></td>
</tr>
<tr>
<td align="center"><img src="docs/screenshots/reminders.png" width="190" alt="Reminder settings"><br><sub><b>Weekly reminder</b></sub></td>
<td align="center"><img src="docs/screenshots/input_dark.png" width="190" alt="Input screen in dark mode, imperial units"><br><sub><b>Dark mode · imperial</b></sub></td>
<td align="center"><img src="docs/screenshots/result_dark.png" width="190" alt="Result screen in dark mode"><br><sub><b>Dark result</b></sub></td>
<td align="center"><img src="docs/screenshots/history_dark.png" width="190" alt="Weight chart with goal line in dark mode"><br><sub><b>Weight chart & goal line</b></sub></td>
</tr>
</table>

</div>

---

## 🧮 How BMI works

<div align="center">

<img src="docs/assets/bmi-scale.svg" alt="BMI categories: Underweight below 18.5, Normal 18.5 to 24.9, Overweight 25 to 29.9, Obese 30 and above" width="90%">

</div>

BMI is your weight divided by the square of your height:

$$\text{BMI} = \frac{\text{weight (kg)}}{\text{height (m)}^2}$$

Imperial values are converted first (1 lb = 0.45359237 kg, 1 in = 2.54 cm). For example, **70 kg at 175 cm** gives **22.9**, which is in the *Normal* range.

> [!NOTE]
> BMI is a quick screening number, not a diagnosis. It doesn't account for muscle mass, age or body shape. Talk to a health professional about your own situation.

---

## ⬇ Download

Grab the latest APK from the **[Releases page](https://github.com/HammasT1/BMI_Calculator_Flutter/releases/latest)** and open it on your Android phone. You may need to allow installs from your browser or file manager.

> [!TIP]
> Releases are currently signed with a debug key, so to install a newer version over an older one, uninstall the old app first.

---

## 🚀 Getting started

**Requirements:** [Flutter](https://docs.flutter.dev/get-started/install) 3.47 (stable) · Java 17 · Android SDK

```bash
git clone https://github.com/HammasT1/BMI_Calculator_Flutter.git
cd BMI_Calculator_Flutter/bmi_calculator_app

flutter pub get
flutter run            # on a connected device or emulator
```

<details>
<summary><b>Build an APK yourself</b></summary>

```bash
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk
```

</details>

<details>
<summary><b>Run the checks</b></summary>

```bash
flutter analyze
flutter test
```

</details>

---

## 🧪 Tests

| Test file | Covers |
|---|---|
| `bmi_calculator_test.dart` | BMI formula, category boundaries, unit conversions |
| `storage_test.dart` | History saving and loading, goal progress maths |
| `reminder_test.dart` | Next reminder date, settings, permission handling |
| `progress_chart_test.dart` | Chart data, healthy band, goal line, imperial units |
| `widget_test.dart` | Full calculate flow, button behaviour, small screens with the keyboard open |

---

## 🗂 Project structure

```text
bmi_calculator_app/lib/
├── main.dart                 # App entry, theme switching
├── app_theme.dart            # Light/dark themes, colours, theme menu
├── bmi_calculator.dart       # BMI formula, categories, unit conversions
├── bmi_input_screen.dart     # Main screen: units toggle and inputs
├── bmi_result_screen.dart    # Colour-coded result card
├── history_screen.dart       # Saved results + progress chart
├── progress_chart.dart       # BMI / weight line chart
├── goal_screen.dart          # Target weight and progress ring
├── reminder_screen.dart      # Weekly reminder settings
├── reminder.dart             # Notification scheduling
├── bmi_record.dart           # A saved result
├── history_storage.dart      # Saves history on the device
├── goal.dart                 # Goal model, progress maths, storage
├── category_style.dart       # Category colours
├── gradient_button.dart      # Shared teal gradient button
└── scrollable_centered.dart  # Centred layout that scrolls when needed
```

### Built with

| Package | Used for |
|---|---|
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Saving history, goal, theme and reminder settings |
| [`fl_chart`](https://pub.dev/packages/fl_chart) | Progress chart |
| [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) | Weekly weigh-in reminders |
| [`timezone`](https://pub.dev/packages/timezone) · [`flutter_timezone`](https://pub.dev/packages/flutter_timezone) | Scheduling reminders in local time |

---

## ⚙️ Continuous integration

The [**Build APK**](.github/workflows/build-apk.yml) workflow runs on every push and pull request to `main`. It runs `flutter analyze` and `flutter test`, then builds a release APK and attaches it to the run.

Pushing a version tag also publishes a GitHub Release with the APK:

```bash
git tag v1.1.0
git push origin v1.1.0
```

---

<div align="center">

### 🎨 Colour palette

![#004D40](https://img.shields.io/badge/004D40-004D40?style=flat-square&labelColor=004D40)
![#009688](https://img.shields.io/badge/009688-009688?style=flat-square&labelColor=009688)
![#64FFDA](https://img.shields.io/badge/64FFDA-64FFDA?style=flat-square&labelColor=64FFDA)
![#1976D2](https://img.shields.io/badge/Underweight-1976D2?style=flat-square)
![#388E3C](https://img.shields.io/badge/Normal-388E3C?style=flat-square)
![#EF6C00](https://img.shields.io/badge/Overweight-EF6C00?style=flat-square)
![#D32F2F](https://img.shields.io/badge/Obese-D32F2F?style=flat-square)

<br>

Made with 💚 and Flutter by **[Muhammad Hammas Rasheed](https://github.com/HammasT1)**

<sub>If you find this project useful, consider giving it a ⭐</sub>

</div>
