import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

/// Kind of rim to paint.
enum FrostedBorderKind { none, gradient, solid }

/// Describes the rim painted on top of a frosted surface.
///
/// The default is a vertical gradient rim painted with a single stroked
/// rounded rectangle (no `ShaderMask`, no extra `saveLayer`). The rim always
/// follows the container's radius.
class FrostedBorderStyle extends Equatable {
  final FrostedBorderKind kind;

  /// Base rim color used by the gradient kind when [colors] is null.
  final Color? color;

  /// Explicit gradient colors (overrides [color]).
  final List<Color>? colors;

  /// Gradient stops (length must match [colors]).
  final List<double>? stops;

  final AlignmentGeometry begin;
  final AlignmentGeometry end;

  /// Stroke width. Defaults to the engine config value.
  final double? width;

  /// Flat border used by the solid kind.
  final BoxBorder? border;

  const FrostedBorderStyle._({
    required this.kind,
    this.color,
    this.colors,
    this.stops,
    this.begin = Alignment.topCenter,
    this.end = Alignment.bottomCenter,
    this.width,
    this.border,
  });

  /// Vertical gradient rim (default app look).
  const FrostedBorderStyle.gradient({
    Color? color,
    List<Color>? colors,
    List<double>? stops,
    AlignmentGeometry begin = Alignment.topCenter,
    AlignmentGeometry end = Alignment.bottomCenter,
    double? width,
  }) : this._(
         kind: FrostedBorderKind.gradient,
         color: color,
         colors: colors,
         stops: stops,
         begin: begin,
         end: end,
         width: width,
       );

  /// Flat border, e.g. `Border.all(color: ...)`.
  const FrostedBorderStyle.solid({required BoxBorder border}) : this._(kind: FrostedBorderKind.solid, border: border);

  /// No rim at all.
  const FrostedBorderStyle.none() : this._(kind: FrostedBorderKind.none);

  @override
  List<Object?> get props => [kind, color, colors, stops, begin, end, width, border];
}
