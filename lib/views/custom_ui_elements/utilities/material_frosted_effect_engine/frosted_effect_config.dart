import 'package:equatable/equatable.dart';

/// Tunable app-wide defaults for the frosted effect engine.
///
/// Provide it through `FrostedEffectProvider` to retune every
/// `FrostedContainer` at once, mirroring `AppLayoutConfig`.
class FrostedEffectConfig extends Equatable {
  /// Gaussian blur sigma used while high graphics is on.
  final double sigma;

  /// Tint opacity while the true frosted blur is on.
  final double highGraphicsAlpha;

  /// Tint opacity of the blur-free mimic mode.
  final double lowGraphicsAlpha;

  /// Subtle vertical sheen in mimic mode so it reads as frosted, not flat.
  final bool enableMimicSheen;
  final double mimicSheenTopAlpha;
  final double mimicSheenBottomAlpha;

  final double borderWidth;
  final double borderTopAlpha;
  final double borderUpperMidAlpha;
  final double borderBottomAlpha;

  /// Join the nearest `FrostedBackdropGroup`. Only share a group between
  /// surfaces that do not overlap.
  final bool useBackdropGroup;

  const FrostedEffectConfig({
    this.sigma = 8.0,
    this.highGraphicsAlpha = 0.50,
    this.lowGraphicsAlpha = 0.95,
    this.enableMimicSheen = true,
    this.mimicSheenTopAlpha = 0.08,
    this.mimicSheenBottomAlpha = 0.02,
    this.borderWidth = 1.0,
    this.borderTopAlpha = 0.20,
    this.borderUpperMidAlpha = 0.10,
    this.borderBottomAlpha = 0.10,
    this.useBackdropGroup = true,
  });

  @override
  List<Object?> get props => [
    sigma,
    highGraphicsAlpha,
    lowGraphicsAlpha,
    enableMimicSheen,
    mimicSheenTopAlpha,
    mimicSheenBottomAlpha,
    borderWidth,
    borderTopAlpha,
    borderUpperMidAlpha,
    borderBottomAlpha,
    useBackdropGroup,
  ];
}
