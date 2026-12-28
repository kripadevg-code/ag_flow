import 'package:material_ui/material_ui.dart';

/// The app's look: indigo for actions, and one colour per project.
abstract class AppTheme {
  static const _indigo = Color(0xFF4353E0);
  static const _projectColors = [
    Color(0xFF4353E0),
    Color(0xFFD9480F),
    Color(0xFF0B7A75),
    Color(0xFFA61E6B),
    Color(0xFF8A6100),
  ];
  static const _projectIcons = [
    Icons.language_rounded,
    Icons.phone_iphone_rounded,
    Icons.apartment_rounded,
    Icons.groups_rounded,
    Icons.landscape_rounded,
  ];

  /// The colour of the project with [id], the same on every screen.
  static Color projectColor(int id) => _projectColors[(id - 1) % _projectColors.length];

  static IconData projectIcon(int id) => _projectIcons[(id - 1) % _projectIcons.length];

  static ThemeData of(Brightness brightness) {
    final light = brightness == Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: _indigo,
      brightness: brightness,
      primary: light ? _indigo : null,
      surface: light ? const Color(0xFFF4F5FA) : null,
      surfaceContainerLowest: light ? Colors.white : const Color(0xFF22232B),
    );
    final text = ThemeData(colorScheme: scheme).textTheme;
    return ThemeData(
      colorScheme: scheme,
      textTheme: text.copyWith(
        headlineMedium: text.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
          height: 1.15,
        ),
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        elevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 54),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
