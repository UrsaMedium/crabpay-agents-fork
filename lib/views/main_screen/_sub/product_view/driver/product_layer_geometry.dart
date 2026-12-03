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
  static const double _kDismissVelocityThreshold = 420.0;
  static const double _kSnapVelocityThreshold = 240.0;
  static const double _kRubberBandFactor = 0.35;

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

    // 1. Ground stop: hero targets pageWidth - heroBottomInset, clamped to
    //    keep the description header + peeking buy bar comfortably visible.
    final double minGroundDescTop = math.min(
      safeViewport * 0.35,
      math.max(appBarBottom, safeViewport - buyPeekHeight - resolvedDescHeader - padding),
    );
    final double maxGroundDescTop = math.max(
      minGroundDescTop,
      safeViewport - buyPeekHeight - resolvedDescHeader - padding * 2,
    );
    final double preferredGroundDescTop = safePageWidth - heroBottomInset;
    double groundDescTop = _clamp(preferredGroundDescTop, minGroundDescTop, maxGroundDescTop);

    // If we know the description body is short, gently expand the hero so
    // there is no empty void below a 1-2 line description.
    if (descBodyHeight != null && descBodyHeight > 0) {
      final double totalDescNatural = resolvedDescHeader + descBodyHeight + buyPeekHeight + padding;
      final double fitDescTop = safeViewport - totalDescNatural;
      if (fitDescTop > groundDescTop) {
        groundDescTop = _clamp(fitDescTop, groundDescTop, maxGroundDescTop);
      }
    }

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

    // Keep the product title peeking cleanly right above the buy sheet.
    final double buyDescTop = _clamp(
      buyOpenTop - descPeekHeight,
      appBarBottom,
      groundDescTop,
    );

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
  /// Never dismisses directly from `buyLayer` or `descriptionLayer`.
  LayerSnapResult resolveSnap({
    required double startProgress,
    required double currentProgress,
    required double velocity,
  }) {
    final bool startedAtGround = startProgress < 0.25;
    if (startedAtGround && (currentProgress <= -0.22 || velocity > _kDismissVelocityThreshold)) {
      return const LayerSnapResult(
        targetLayer: ProductViewLayers.groundLayer,
        shouldDismiss: true,
      );
    }

    if (!hasDistinctDescriptionLayer) {
      if (velocity < -_kSnapVelocityThreshold) {
        return const LayerSnapResult(targetLayer: ProductViewLayers.buyLayer, shouldDismiss: false);
      }
      if (velocity > _kSnapVelocityThreshold) {
        return const LayerSnapResult(targetLayer: ProductViewLayers.groundLayer, shouldDismiss: false);
      }
      return LayerSnapResult(
        targetLayer: currentProgress >= 1.0 ? ProductViewLayers.buyLayer : ProductViewLayers.groundLayer,
        shouldDismiss: false,
      );
    }

    // Fast flicks step at most one layer at a time.
    if (velocity < -_kSnapVelocityThreshold) {
      if (startProgress < 0.5) {
        return const LayerSnapResult(targetLayer: ProductViewLayers.descriptionLayer, shouldDismiss: false);
      }
      return const LayerSnapResult(targetLayer: ProductViewLayers.buyLayer, shouldDismiss: false);
    }
    if (velocity > _kSnapVelocityThreshold) {
      if (startProgress > 1.5) {
        return const LayerSnapResult(targetLayer: ProductViewLayers.descriptionLayer, shouldDismiss: false);
      }
      return const LayerSnapResult(targetLayer: ProductViewLayers.groundLayer, shouldDismiss: false);
    }

    if (currentProgress < 0.5) {
      return const LayerSnapResult(targetLayer: ProductViewLayers.groundLayer, shouldDismiss: false);
    }
    if (currentProgress < 1.5) {
      return const LayerSnapResult(targetLayer: ProductViewLayers.descriptionLayer, shouldDismiss: false);
    }
    return const LayerSnapResult(targetLayer: ProductViewLayers.buyLayer, shouldDismiss: false);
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
