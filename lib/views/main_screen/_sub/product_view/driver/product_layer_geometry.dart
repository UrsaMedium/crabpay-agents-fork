import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

enum ProductViewLayers { groundLayer, descriptionLayer, buyLayer }

@immutable
class LayerStop extends Equatable {
  final double descTop;
  final double buyTop;

  const LayerStop({
    required this.descTop,
    required this.buyTop,
  });

  @override
  List<Object?> get props => [descTop, buyTop];
}

@immutable
class LayerSnapResult extends Equatable {
  final ProductViewLayers targetLayer;
  final bool shouldDismiss;

  const LayerSnapResult({
    required this.targetLayer,
    required this.shouldDismiss,
  });

  @override
  List<Object?> get props => [targetLayer, shouldDismiss];
}

/// Pure, height-adaptive geometry solver for the 3-layer product view
/// (ground -> description -> buy).
///
/// All vertical coordinates are top-Y offsets relative to the Scaffold body
/// (where `0.0` is the top of the screen). Both sheets are anchored to
/// `bottom: 0`, so their visible height is `viewportHeight - top`.
@immutable
class ProductLayerGeometry extends Equatable {
  static const double _kMinDescriptionLift = 36.0;
  static const double _kDismissVelocityThreshold = 360.0;
  static const double _kSnapVelocityThreshold = 150.0;
  static const double _kRubberBandFactor = 0.35;
  static const double _kDescriptionDismissProgress = 0.72;

  final LayerStop ground;
  final LayerStop description;
  final LayerStop buy;

  /// `false` when the description already fits cleanly in `groundLayer`,
  /// allowing a single swipe between `groundLayer` and `buyLayer`.
  final bool hasDistinctDescriptionLayer;

  final double viewportHeight;
  final double appBarBottom;
  final double effectiveBottomInset;
  final double buyPeekHeight;
  final double descPeekHeight;
  final double heroBottomInset;

  const ProductLayerGeometry({
    required this.ground,
    required this.description,
    required this.buy,
    required this.hasDistinctDescriptionLayer,
    required this.viewportHeight,
    required this.appBarBottom,
    required this.effectiveBottomInset,
    required this.buyPeekHeight,
    required this.descPeekHeight,
    required this.heroBottomInset,
  });

  factory ProductLayerGeometry.solve({
    required double viewportHeight,
    required double pageWidth,
    required double topPadding,
    required double bottomPadding,
    required double keyboardInset,
    required double appBarHeight,
    required double padding,
    required double tapTargetSize,
    required double buttonRowHeight,
    required double priceDisplayHeight,
    required double heroBottomInset,
    required double? descHeaderHeight,
    required double? descBodyHeight,
    required double? buyHeaderHeight,
    required double? buyFieldsHeight,
  }) {
    final double safeViewport = viewportHeight.isFinite && viewportHeight > 0 ? viewportHeight : 800.0;
    final double safePageWidth = pageWidth.isFinite && pageWidth > 0 ? pageWidth : 390.0;
    final double safeBottomPadding = math.max(0.0, bottomPadding);
    final double safeKeyboard = math.max(0.0, keyboardInset);
    final double effectiveBottomInset = math.max(safeBottomPadding, safeKeyboard);
    final double appBarBottom = math.max(0.0, topPadding) + math.max(tapTargetSize, appBarHeight) + padding;

    final double resolvedDescHeader = (descHeaderHeight != null && descHeaderHeight > 0)
        ? descHeaderHeight
        : tapTargetSize + padding * 2;
    final double resolvedBuyHeader = (buyHeaderHeight != null && buyHeaderHeight > 0)
        ? buyHeaderHeight
        : tapTargetSize + padding * 2;

    final double buyPeekHeight = resolvedBuyHeader + safeBottomPadding;
    final double descPeekHeight = resolvedDescHeader;

    // 1. Ground stop: hero targets a 3:4 (width:height) frame, clamped to
    //    keep the description header + peeking buy bar comfortably visible.
    final double minGroundDescTop = math.min(
      safeViewport * 0.35,
      math.max(appBarBottom, safeViewport - buyPeekHeight - resolvedDescHeader - padding),
    );
    final double maxGroundDescTop = math.max(
      minGroundDescTop,
      safeViewport - buyPeekHeight - resolvedDescHeader - padding * 2,
    );
    final double preferredGroundDescTop = safePageWidth * (4.0 / 3.0) - heroBottomInset;
    final double groundDescTop = _clamp(preferredGroundDescTop, minGroundDescTop, maxGroundDescTop);

    final double groundBuyTop = math.max(groundDescTop + resolvedDescHeader, safeViewport - buyPeekHeight);
    final LayerStop ground = LayerStop(descTop: groundDescTop, buyTop: groundBuyTop);

    // 2. Description stop: rises just enough to show the description body
    //    (plus space for the peeking buy bar), capped at appBarBottom.
    final double naturalDescHeight = resolvedDescHeader + (descBodyHeight ?? safeViewport * 0.35) + buyPeekHeight + padding;
    final double maxDescOpenTop = math.max(appBarBottom, groundDescTop);
    final double descOpenTop = _clamp(safeViewport - naturalDescHeight, appBarBottom, maxDescOpenTop);
    final bool hasDistinctDescriptionLayer = (groundDescTop - descOpenTop) >= _kMinDescriptionLift;

    final LayerStop description = hasDistinctDescriptionLayer ? LayerStop(descTop: descOpenTop, buyTop: groundBuyTop) : ground;

    // 3. Buy stop: opens to fit the buy fields + floating cost/button bar +
    //    effectiveBottomInset, never colliding with the AppBar.
    final double minBuyHeight = resolvedBuyHeader + priceDisplayHeight + buttonRowHeight + padding * 3 + effectiveBottomInset;
    final double naturalBuyHeight = (buyFieldsHeight != null && buyFieldsHeight > 0)
        ? math.max(minBuyHeight, resolvedBuyHeader + buyFieldsHeight + effectiveBottomInset)
        : math.max(minBuyHeight, safeViewport * 0.52 + effectiveBottomInset);

    // Prefer leaving descPeekHeight above the buy sheet; under tight keyboard
    // constraints, allow buyTop up to appBarBottom.
    final double preferredMinBuyTop = appBarBottom + descPeekHeight;
    final double minBuyTop = (safeViewport - preferredMinBuyTop) >= minBuyHeight * 0.75 ? preferredMinBuyTop : appBarBottom;
    final double maxBuyTop = math.max(minBuyTop, groundBuyTop - padding);
    final double buyOpenTop = _clamp(safeViewport - naturalBuyHeight, minBuyTop, maxBuyTop);

    // Keep the product title peeking cleanly right above the buy sheet. No
    // upper clamp: a short buy sheet must not leave a gap where the scrolled
    // description body could peek through.
    final double buyDescTop = math.max(appBarBottom, buyOpenTop - descPeekHeight);

    final LayerStop buy = LayerStop(descTop: buyDescTop, buyTop: buyOpenTop);

    return ProductLayerGeometry(
      ground: ground,
      description: description,
      buy: buy,
      hasDistinctDescriptionLayer: hasDistinctDescriptionLayer,
      viewportHeight: safeViewport,
      appBarBottom: appBarBottom,
      effectiveBottomInset: effectiveBottomInset,
      buyPeekHeight: buyPeekHeight,
      descPeekHeight: descPeekHeight,
      heroBottomInset: heroBottomInset,
    );
  }

  double progressForLayer(ProductViewLayers layer) {
    switch (layer) {
      case ProductViewLayers.groundLayer:
        return 0.0;
      case ProductViewLayers.descriptionLayer:
        return hasDistinctDescriptionLayer ? 1.0 : 0.0;
      case ProductViewLayers.buyLayer:
        return 2.0;
    }
  }

  LayerStop interpolate(double progress) {
    if (progress < 0.0) {
      final double pull = (-progress) * viewportHeight * 0.25 * _kRubberBandFactor;
      return LayerStop(
        descTop: ground.descTop + pull,
        buyTop: ground.buyTop + pull,
      );
    }

    if (!hasDistinctDescriptionLayer) {
      final double t = _clamp(progress / 2.0, 0.0, 1.0);
      return LayerStop(
        descTop: _lerp(ground.descTop, buy.descTop, t),
        buyTop: _lerp(ground.buyTop, buy.buyTop, t),
      );
    }

    if (progress <= 1.0) {
      final double t = _clamp(progress, 0.0, 1.0);
      return LayerStop(
        descTop: _lerp(ground.descTop, description.descTop, t),
        buyTop: _lerp(ground.buyTop, description.buyTop, t),
      );
    }

    final double t = _clamp(progress - 1.0, 0.0, 1.0);
    return LayerStop(
      descTop: _lerp(description.descTop, buy.descTop, t),
      buyTop: _lerp(description.buyTop, buy.buyTop, t),
    );
  }

  double heroHeightFor(double descTop) => math.max(0.0, descTop + heroBottomInset);

  /// Converts a vertical pointer delta (`dy < 0` is dragging up) into a
  /// progress delta matching the active segment's pixel travel 1:1.
  double deltaProgressForDrag({
    required double currentProgress,
    required double dy,
  }) {
    if (dy == 0.0) return 0.0;

    if (currentProgress < 0.0 || (currentProgress == 0.0 && dy > 0.0)) {
      final double dismissSpan = math.max(120.0, viewportHeight * 0.25);
      return -dy / dismissSpan;
    }

    if (!hasDistinctDescriptionLayer) {
      final double span = math.max(48.0, ground.buyTop - buy.buyTop);
      return (-dy / span) * 2.0;
    }

    final bool movingIntoBuy = currentProgress > 1.0 || (currentProgress == 1.0 && dy < 0.0);
    if (movingIntoBuy) {
      final double span = math.max(48.0, description.buyTop - buy.buyTop);
      return -dy / span;
    }

    final double span = math.max(48.0, ground.descTop - description.descTop);
    return -dy / span;
  }

  /// Resolves the target layer (or dismiss) after a drag or flick ends.
  ///
  /// Sliding down from either `descriptionLayer` or `groundLayer` dismisses the
  /// route (acts as the back button). `buyLayer` only steps down to
  /// `descriptionLayer` (or `groundLayer` in 2-stop mode) and never dismisses.
  /// [canOpenBuyLayer] is `false` until the user reached the end of the
  /// description during a previous gesture.
  LayerSnapResult resolveSnap({
    required double startProgress,
    required double currentProgress,
    required double velocity,
    bool canOpenBuyLayer = true,
  }) {
    const LayerSnapResult dismiss = LayerSnapResult(
      targetLayer: ProductViewLayers.groundLayer,
      shouldDismiss: true,
    );
    const LayerSnapResult ground = LayerSnapResult(targetLayer: ProductViewLayers.groundLayer, shouldDismiss: false);
    const LayerSnapResult description = LayerSnapResult(
      targetLayer: ProductViewLayers.descriptionLayer,
      shouldDismiss: false,
    );
    const LayerSnapResult buy = LayerSnapResult(targetLayer: ProductViewLayers.buyLayer, shouldDismiss: false);

    final bool startedAtGround = startProgress < 0.25;
    final bool startedInBuy = startProgress > 1.5;

    if (startedAtGround && (currentProgress <= -0.22 || velocity > _kDismissVelocityThreshold)) {
      return dismiss;
    }

    final bool flickedUp = velocity < -_kSnapVelocityThreshold;
    final bool flickedDown = velocity > _kSnapVelocityThreshold;

    if (flickedUp) {
      if (startedInBuy) return canOpenBuyLayer ? buy : description;
      if (startedAtGround && hasDistinctDescriptionLayer) return description;
      return canOpenBuyLayer ? buy : (hasDistinctDescriptionLayer ? description : ground);
    }

    if (flickedDown) {
      if (startedInBuy) return hasDistinctDescriptionLayer ? description : ground;
      // Downward flicks from ground or description behave as the back button.
      return dismiss;
    }

    if (startedAtGround) {
      if (!hasDistinctDescriptionLayer) {
        return currentProgress >= 1.0 && canOpenBuyLayer ? buy : ground;
      }
      return currentProgress >= 0.5 ? description : ground;
    }

    if (startedInBuy) {
      if (currentProgress > 1.5) return buy;
      return hasDistinctDescriptionLayer ? description : ground;
    }

    // Started on the description layer.
    if (currentProgress >= 1.0) {
      return canOpenBuyLayer ? buy : description;
    }
    if (currentProgress <= _kDescriptionDismissProgress) {
      return dismiss;
    }
    return description;
  }

  static double _clamp(double value, double min, double max) {
    if (min >= max) return min;
    return value.clamp(min, max).toDouble();
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  List<Object?> get props => [
    ground,
    description,
    buy,
    hasDistinctDescriptionLayer,
    viewportHeight,
    appBarBottom,
    effectiveBottomInset,
    buyPeekHeight,
    descPeekHeight,
    heroBottomInset,
  ];
}
