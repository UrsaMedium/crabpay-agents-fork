import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/frosted_effect_config.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/frosted_effect_types.dart';
import 'package:material_ui/material_ui.dart';

/// Paints a gradient rim with a single stroked rounded rectangle, never
/// calling `saveLayer`. Solid rims are painted by `FrostedContainer` itself.
class FrostedBorderPainter extends CustomPainter {
  final FrostedBorderStyle style;
  final BorderRadius borderRadius;
  final Color outlineColor;
  final FrostedEffectConfig config;
  final TextDirection textDirection;

  const FrostedBorderPainter({
    required this.style,
    required this.borderRadius,
    required this.outlineColor,
    required this.config,
    required this.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final strokeWidth = style.width ?? config.borderWidth;
    final gradient = LinearGradient(
      begin: style.begin,
      end: style.end,
      colors: style.colors ?? _defaultColors(),
      stops: style.stops,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = gradient.createShader(rect, textDirection: textDirection);

    canvas.drawRRect(borderRadius.toRRect(rect).deflate(strokeWidth / 2), paint);
  }

  List<Color> _defaultColors() {
    final base = style.color ?? outlineColor;
    return [
      base.withValues(alpha: config.borderTopAlpha),
      base.withValues(alpha: config.borderUpperMidAlpha),
      Colors.transparent,
      Colors.transparent,
      base.withValues(alpha: config.borderBottomAlpha),
    ];
  }

  @override
  bool shouldRepaint(covariant FrostedBorderPainter oldDelegate) {
    return oldDelegate.style != style ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.outlineColor != outlineColor ||
        oldDelegate.config != config ||
        oldDelegate.textDirection != textDirection;
  }
}
