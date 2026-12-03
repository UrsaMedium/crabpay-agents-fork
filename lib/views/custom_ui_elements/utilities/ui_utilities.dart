import 'package:material_ui/material_ui.dart';

const inRadius = 24.0;

extension ContextExtensions on BuildContext {
  ColorScheme get appColorScheme => Theme.of(this).colorScheme;
  // bool get highGraphics => true;
}

const double globalCornerRadius = 24;

/// Formats a RUB amount without trailing `.00` and with two decimals when a
/// fractional part exists (e.g. `431 ₽`, `98.90 ₽`).
String formatRubPrice(double price) {
  final rounded = double.parse(price.toStringAsFixed(2));
  final isWhole = rounded == rounded.truncateToDouble();
  final value = isWhole ? rounded.toStringAsFixed(0) : rounded.toStringAsFixed(2);
  return '$value ₽';
}
