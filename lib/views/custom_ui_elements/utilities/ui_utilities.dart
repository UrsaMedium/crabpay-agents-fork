import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';

const inRadius = 24.0;

final GlobalKey<ScaffoldMessengerState> appScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

extension ContextExtensions on BuildContext {
  ColorScheme get appColorScheme => Theme.of(this).colorScheme;
  // bool get highGraphics => true;
}

const double globalCornerRadius = 24;

/// Allows touch, trackpad and stylus dragging while preserving mouse wheel and
/// desktop text selection behavior.
class AppWebScrollBehavior extends MaterialScrollBehavior {
  const AppWebScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
  };
}

bool isMobileWebViewport(BuildContext context) {
  if (!kIsWeb) return false;
  return MediaQuery.sizeOf(context).width <= 600;
}

/// Shows themed, web-safe feedback through [ScaffoldMessenger] instead of
/// native-only toast plugins.
void showAppFeedback(BuildContext context, String message, {bool isError = false, double bottomMargin = 16}) {
  if (message.trim().isEmpty) return;

  final messenger = ScaffoldMessenger.maybeOf(context) ?? appScaffoldMessengerKey.currentState;
  if (messenger == null) return;

  final scheme = context.appColorScheme;
  final isWide = MediaQuery.sizeOf(context).width > 600;

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        width: isWide ? 560 : null,
        margin: isWide ? null : EdgeInsets.fromLTRB(16, 0, 16, bottomMargin),
        backgroundColor: isError ? scheme.errorContainer : scheme.inverseSurface,
        content: Text(
          message,
          style: TextStyle(color: isError ? scheme.onErrorContainer : scheme.onInverseSurface),
        ),
      ),
    );
}

/// Formats a RUB amount without trailing `.00` and with two decimals when a
/// fractional part exists (e.g. `431 ₽`, `98.90 ₽`).
String formatRubPrice(double price) {
  final rounded = double.parse(price.toStringAsFixed(2));
  final isWhole = rounded == rounded.truncateToDouble();
  final value = isWhole ? rounded.toStringAsFixed(0) : rounded.toStringAsFixed(2);
  return '$value ₽';
}
