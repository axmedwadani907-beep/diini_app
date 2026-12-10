import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const Color darkGreen = Color(0xFF073B2D);
const Color emerald = Color(0xFF087A58);
const Color gold = Color(0xFFE4B95B);
const Color cream = Color(0xFFF7F5ED);

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);
final ValueNotifier<bool> hapticsNotifier = ValueNotifier(true);

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(seedColor: emerald, brightness: b)
      .copyWith(
    primary: dark ? const Color(0xFF3CBF98) : emerald,
    secondary: gold,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? const Color(0xFF0B1512) : cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: darkGreen,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      elevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? const Color(0xFF0F1C18) : Colors.white,
      indicatorColor: gold.withValues(alpha: 0.35),
      height: 68,
    ),
  );
}

bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;

Color cardColor(BuildContext c) =>
    isDark(c) ? const Color(0xFF14241F) : Colors.white;

Color inkColor(BuildContext c) => isDark(c) ? Colors.white : darkGreen;

Color subColor(BuildContext c) => isDark(c) ? Colors.white70 : Colors.black54;

Color accentColor(BuildContext c) => Theme.of(c).colorScheme.primary;

void haptic([bool heavy = false]) {
  if (!hapticsNotifier.value) return;
  if (heavy) {
    HapticFeedback.heavyImpact();
  } else {
    HapticFeedback.selectionClick();
  }
}
