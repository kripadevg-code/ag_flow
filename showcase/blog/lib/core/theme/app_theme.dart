import 'package:material_ui/material_ui.dart';

/// The magazine's look: serif headlines, black ink on white, one red.
abstract class AppTheme {
  static const _red = Color(0xFFC8102E);

  /// Each platform's own serif, so no font has to ship with the app.
  static const serif = 'Georgia';
  static const serifFallback = ['Noto Serif', 'serif'];

  static ThemeData of(Brightness brightness) {
    final light = brightness == Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: _red,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.neutral,
      primary: light ? _red : const Color(0xFFFF6B7A),
      surface: light ? Colors.white : const Color(0xFF121214),
      onSurface: light ? const Color(0xFF16161A) : const Color(0xFFEDEDF0),
    );
    final text = ThemeData(colorScheme: scheme).textTheme;
    TextStyle? headline(TextStyle? style, double height) => style?.copyWith(
      fontFamily: serif,
      fontFamilyFallback: serifFallback,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      height: height,
    );
    return ThemeData(
      colorScheme: scheme,
      textTheme: text.copyWith(
        headlineLarge: headline(text.headlineLarge, 1.18),
        headlineMedium: headline(text.headlineMedium, 1.2),
        headlineSmall: headline(text.headlineSmall, 1.22),
        titleMedium: headline(text.titleMedium, 1.3)?.copyWith(fontSize: 18),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(64, 52)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
