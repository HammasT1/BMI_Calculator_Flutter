import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the user's theme choice (system / light / dark) and saves it.
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController() : super(ThemeMode.system);

  static const _key = 'theme_mode';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    value = ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setMode(ThemeMode mode) async {
    value = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }
}

final themeController = ThemeController();

class AppTheme {
  static ThemeData light = ThemeData(
    primarySwatch: Colors.teal,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    fontFamily: 'Roboto',
  );

  static ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    primarySwatch: Colors.teal,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    fontFamily: 'Roboto',
  );

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  /// Teal used for headings, labels and borders; lighter in dark mode so it stays readable.
  static Color accent(BuildContext context) =>
      isDark(context) ? Colors.teal.shade200 : Colors.teal;

  /// Gradient used in the app bars.
  static List<Color> appBarGradient(BuildContext context) => isDark(context)
      ? const [Color(0xFF00695C), Color(0xFF004D40)]
      : const [Colors.teal, Colors.tealAccent];

  /// Background gradient behind each screen.
  static List<Color> backgroundGradient(BuildContext context) => isDark(context)
      ? const [Color(0xFF00403A), Color(0xFF121212)]
      : const [Colors.tealAccent, Colors.white];
}

/// App bar button that lets the user pick System, Light or Dark.
class ThemeModeButton extends StatelessWidget {
  const ThemeModeButton({super.key});

  static const _icons = {
    ThemeMode.system: Icons.brightness_auto,
    ThemeMode.light: Icons.light_mode,
    ThemeMode.dark: Icons.dark_mode,
  };

  static const _labels = {
    ThemeMode.system: 'System',
    ThemeMode.light: 'Light',
    ThemeMode.dark: 'Dark',
  };

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeController,
      builder: (context, mode, _) => PopupMenuButton<ThemeMode>(
        icon: Icon(_icons[mode], color: Colors.white),
        tooltip: 'Theme',
        initialValue: mode,
        onSelected: themeController.setMode,
        itemBuilder: (context) => [
          for (final m in ThemeMode.values)
            PopupMenuItem(
              value: m,
              child: Row(
                children: [
                  Icon(_icons[m], size: 20),
                  const SizedBox(width: 12),
                  Text(_labels[m]!),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
