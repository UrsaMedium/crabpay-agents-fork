import 'package:material_ui/material_ui.dart';

class AppTheme {
  static ThemeData light(ColorScheme? dynamicLight) {
    final scheme = dynamicLight != null
        ? ColorScheme.fromSeed(
            seedColor: dynamicLight.primary,
            brightness: Brightness.light,
          )
        : ColorScheme.fromSeed(
            seedColor: Colors.red,
            brightness: Brightness.light,
          );
    return _build(scheme);
  }

  static ThemeData dark(ColorScheme? dynamicDark) {
    final scheme = dynamicDark != null
        ? ColorScheme.fromSeed(
            seedColor: dynamicDark.primary,
            brightness: Brightness.dark,
          )
        : ColorScheme.fromSeed(
            seedColor: Colors.red,
            brightness: Brightness.dark,
          );
    return _build(scheme);
  }

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final textTheme = base.textTheme.copyWith(
      bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 16),
      titleMedium: base.textTheme.titleMedium?.copyWith(fontSize: 16),
    );

    return base.copyWith(
      textTheme: textTheme,
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: const TextStyle(fontSize: 16),
        hintStyle: TextStyle(fontSize: 16, color: scheme.onSurfaceVariant),
        floatingLabelStyle: TextStyle(fontSize: 16, color: scheme.primary),
        errorStyle: TextStyle(fontSize: 13, color: scheme.error),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withValues(alpha: 0.3),
        selectionHandleColor: scheme.primary,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>((states) {
          final isActive = states.contains(WidgetState.dragged) || states.contains(WidgetState.hovered);
          return scheme.onSurface.withValues(alpha: isActive ? 0.6 : 0.35);
        }),
        thickness: const WidgetStatePropertyAll<double>(6),
        radius: const Radius.circular(8),
      ),
    );
  }
}
