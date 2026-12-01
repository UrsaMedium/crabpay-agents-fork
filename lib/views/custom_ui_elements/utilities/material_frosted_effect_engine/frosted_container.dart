import 'dart:ui' as ui;

import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/frosted_border_painter.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/frosted_effect_config.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/frosted_effect_scope.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/frosted_effect_types.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:material_ui/material_ui.dart';

/// A rounded surface with a frosted glass look.
///
/// * High graphics: a live blur that covers only this surface, with the tint
///   painted above it. The child sits outside the blur subtree.
/// * Low graphics: a blur-free tint (plus an optional sheen). No
///   `BackdropFilter` is built at all.
/// * The rim is a single stroked gradient, not a `ShaderMask`.
///
/// Defaults come from the nearest [FrostedEffectScope] config. Wrap screens in
/// a `FrostedBackdropGroup` to share one backdrop capture between surfaces
/// that do not overlap.
class FrostedContainer extends StatelessWidget {
  final Widget? child;
  final AlignmentGeometry? alignment;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;

  /// Radius of the surface, clip, and rim.
  final BorderRadiusGeometry borderRadius;

  /// Tint color. Defaults to `surfaceContainerHigh`.
  final Color? color;

  /// Optional gradient drawn instead of the flat tint.
  final Gradient? gradient;

  /// Shadows painted behind the surface.
  final List<BoxShadow>? boxShadow;

  final FrostedBorderStyle border;

  /// `true` is the true frosted blur, `false` the cheap tint, `null` follows
  /// the nearest [FrostedEffectScope].
  final bool? highGraphics;

  /// Overrides the config blur sigma.
  final double? sigma;

  const FrostedContainer({
    super.key,
    this.child,
    this.alignment,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.constraints,
    this.borderRadius = BorderRadius.zero,
    this.color,
    this.gradient,
    this.boxShadow,
    this.border = const FrostedBorderStyle.gradient(),
    this.highGraphics,
    this.sigma,
  });

  @override
  Widget build(BuildContext context) {
    final scope = FrostedEffectScope.maybeOf(context);
    final config = scope?.config ?? const FrostedEffectConfig();
    final isHighGraphics = highGraphics ?? scope?.highGraphics ?? false;
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final radius = borderRadius.resolve(direction);
    final colorScheme = context.appColorScheme;

    Widget fill = DecoratedBox(
      decoration: BoxDecoration(
        color: (color ?? colorScheme.surfaceContainerHigh).withValues(
          alpha: isHighGraphics ? config.highGraphicsAlpha : config.lowGraphicsAlpha,
        ),
        gradient: gradient,
      ),
    );

    if (isHighGraphics) {
      final filter = ui.ImageFilter.blur(sigmaX: sigma ?? config.sigma, sigmaY: sigma ?? config.sigma);
      fill = config.useBackdropGroup
          ? BackdropFilter.grouped(filter: filter, child: fill)
          : BackdropFilter(filter: filter, child: fill);
    } else if (config.enableMimicSheen) {
      fill = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: config.mimicSheenTopAlpha),
              Colors.transparent,
              Colors.black.withValues(alpha: config.mimicSheenBottomAlpha),
            ],
          ),
        ),
        child: fill,
      );
    }

    final rim = switch (border.kind) {
      FrostedBorderKind.none => null,
      FrostedBorderKind.solid => DecoratedBox(
        decoration: BoxDecoration(borderRadius: radius, border: border.border),
      ),
      FrostedBorderKind.gradient => CustomPaint(
        painter: FrostedBorderPainter(
          style: border,
          borderRadius: radius,
          outlineColor: colorScheme.outline,
          config: config,
          textDirection: direction,
        ),
      ),
    };

    Widget surface = ClipRRect(
      borderRadius: radius,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(child: fill),
          Material(
            type: MaterialType.transparency,
            child: Container(alignment: alignment, padding: padding, child: child),
          ),
          if (rim != null) Positioned.fill(child: IgnorePointer(child: rim)),
        ],
      ),
    );

    if (boxShadow != null && boxShadow!.isNotEmpty) {
      surface = DecoratedBox(
        decoration: BoxDecoration(borderRadius: radius, boxShadow: boxShadow),
        child: surface,
      );
    }

    return Container(width: width, height: height, constraints: constraints, margin: margin, child: surface);
  }
}
