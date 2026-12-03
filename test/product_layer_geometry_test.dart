import 'package:crabpay/views/main_screen/_sub/product_view/driver/product_layer_geometry.dart';
import 'package:flutter_test/flutter_test.dart';

ProductLayerGeometry _solve({
  double viewportHeight = 844.0,
  double pageWidth = 390.0,
  double topPadding = 44.0,
  double bottomPadding = 34.0,
  double keyboardInset = 0.0,
  double? descHeaderHeight = 64.0,
  double? descBodyHeight = 360.0,
  double? buyHeaderHeight = 56.0,
  double? buyFieldsHeight = 340.0,
}) {
  return ProductLayerGeometry.solve(
    viewportHeight: viewportHeight,
    pageWidth: pageWidth,
    topPadding: topPadding,
    bottomPadding: bottomPadding,
    keyboardInset: keyboardInset,
    appBarHeight: 48.0,
    padding: 8.0,
    tapTargetSize: 48.0,
    buttonRowHeight: 56.0,
    priceDisplayHeight: 44.0,
    heroBottomInset: 24.0,
    descHeaderHeight: descHeaderHeight,
    descBodyHeight: descBodyHeight,
    buyHeaderHeight: buyHeaderHeight,
    buyFieldsHeight: buyFieldsHeight,
  );
}

void main() {
  group('ProductLayerGeometry.solve', () {
    test('standard phone with long description and tall buy fields produces 3 distinct ordered stops', () {
      final geo = _solve(
        viewportHeight: 844.0,
        descBodyHeight: 420.0,
        buyFieldsHeight: 420.0,
      );

      expect(geo.hasDistinctDescriptionLayer, isTrue);
      expect(geo.ground.descTop, greaterThan(geo.description.descTop));
      expect(geo.description.descTop, greaterThanOrEqualTo(geo.appBarBottom));
      expect(geo.buy.buyTop, lessThan(geo.ground.buyTop));
      expect(geo.buy.buyTop, greaterThanOrEqualTo(geo.appBarBottom));
      expect(geo.buy.descTop, lessThanOrEqualTo(geo.buy.buyTop));
      expect(geo.heroHeightFor(geo.ground.descTop), greaterThan(0));
    });

    test('ground hero keeps a 3:4 (width:height) ratio on a standard phone', () {
      final geo = _solve(viewportHeight: 844.0, pageWidth: 390.0);
      expect(geo.heroHeightFor(geo.ground.descTop), closeTo(390.0 * 4 / 3, 0.01));
    });

    test('short buy sheet keeps the description header flush above it (no body peek)', () {
      final geo = _solve(
        viewportHeight: 844.0,
        descBodyHeight: 420.0,
        buyFieldsHeight: 120.0,
      );

      expect(geo.buy.buyTop - geo.buy.descTop, closeTo(geo.descPeekHeight, 0.01));
      expect(geo.hasDistinctDescriptionLayer, isTrue);
    });

    test('sliding down from descriptionLayer dismisses like the back button', () {
      final geo = _solve(descBodyHeight: 420.0, buyFieldsHeight: 420.0);

      final flickDown = geo.resolveSnap(
        startProgress: 1.0,
        currentProgress: 0.85,
        velocity: 500.0,
      );
      expect(flickDown.shouldDismiss, isTrue);

      final slowDragDown = geo.resolveSnap(
        startProgress: 1.0,
        currentProgress: 0.6,
        velocity: 0.0,
      );
      expect(slowDragDown.shouldDismiss, isTrue);

      final buyFlickDown = geo.resolveSnap(
        startProgress: 2.0,
        currentProgress: 1.7,
        velocity: 500.0,
      );
      expect(buyFlickDown.shouldDismiss, isFalse);
      expect(buyFlickDown.targetLayer, equals(ProductViewLayers.descriptionLayer));
    });

    test('buy layer cannot be reached before the description end is unlocked', () {
      final geo = _solve(descBodyHeight: 420.0, buyFieldsHeight: 420.0);

      final fromGroundLocked = geo.resolveSnap(
        startProgress: 0.0,
        currentProgress: 1.0,
        velocity: -900.0,
        canOpenBuyLayer: false,
      );
      expect(fromGroundLocked.targetLayer, equals(ProductViewLayers.descriptionLayer));

      final fromDescLocked = geo.resolveSnap(
        startProgress: 1.0,
        currentProgress: 2.0,
        velocity: -900.0,
        canOpenBuyLayer: false,
      );
      expect(fromDescLocked.targetLayer, equals(ProductViewLayers.descriptionLayer));

      final fromDescUnlocked = geo.resolveSnap(
        startProgress: 1.0,
        currentProgress: 2.0,
        velocity: -900.0,
      );
      expect(fromDescUnlocked.targetLayer, equals(ProductViewLayers.buyLayer));
    });

    test('short description that fits on ground skips descriptionLayer (2-stop mode)', () {
      final geo = _solve(
        viewportHeight: 844.0,
        descBodyHeight: 40.0,
        buyFieldsHeight: 280.0,
      );

      expect(geo.hasDistinctDescriptionLayer, isFalse);
      expect(geo.description, equals(geo.ground));
      expect(geo.progressForLayer(ProductViewLayers.descriptionLayer), equals(0.0));
      expect(geo.progressForLayer(ProductViewLayers.buyLayer), equals(2.0));
    });

    test('short web viewport and tiny viewport never produce negative hero height or invalid clamps', () {
      for (final height in [520.0, 260.0]) {
        final geo = _solve(
          viewportHeight: height,
          pageWidth: 600.0,
          topPadding: 0.0,
          bottomPadding: 0.0,
          descBodyHeight: 300.0,
          buyFieldsHeight: 400.0,
        );

        expect(geo.heroHeightFor(geo.ground.descTop), greaterThanOrEqualTo(0.0));
        expect(geo.heroHeightFor(geo.description.descTop), greaterThanOrEqualTo(0.0));
        expect(geo.heroHeightFor(geo.buy.descTop), greaterThanOrEqualTo(0.0));
        expect(geo.buy.buyTop, greaterThanOrEqualTo(geo.appBarBottom));
      }
    });

    test('keyboard inset increases effectiveBottomInset and keeps buy sheet above keyboard', () {
      final closed = _solve(viewportHeight: 844.0, keyboardInset: 0.0, buyFieldsHeight: 220.0);
      final open = _solve(viewportHeight: 844.0, keyboardInset: 300.0, buyFieldsHeight: 220.0);

      expect(open.effectiveBottomInset, equals(300.0));
      expect(open.buy.buyTop, lessThan(closed.buy.buyTop));
      expect(open.buy.buyTop, greaterThanOrEqualTo(open.appBarBottom));
    });
  });

  group('ProductLayerGeometry interpolation & snap', () {
    test('interpolation is monotonic from ground (0) -> description (1) -> buy (2)', () {
      final geo = _solve(descBodyHeight: 420.0, buyFieldsHeight: 420.0);
      final s0 = geo.interpolate(0.0);
      final s05 = geo.interpolate(0.5);
      final s1 = geo.interpolate(1.0);
      final s15 = geo.interpolate(1.5);
      final s2 = geo.interpolate(2.0);

      expect(s0, equals(geo.ground));
      expect(s1, equals(geo.description));
      expect(s2, equals(geo.buy));
      expect(s05.descTop, lessThan(s0.descTop));
      expect(s05.descTop, greaterThan(s1.descTop));
      expect(s15.buyTop, lessThan(s1.buyTop));
      expect(s15.buyTop, greaterThan(s2.buyTop));
    });

    test('snap dismisses from groundLayer and never dismisses from buyLayer', () {
      final geo = _solve(descBodyHeight: 420.0, buyFieldsHeight: 420.0);

      final fromGroundFlickDown = geo.resolveSnap(
        startProgress: 0.0,
        currentProgress: -0.1,
        velocity: 600.0,
      );
      expect(fromGroundFlickDown.shouldDismiss, isTrue);

      final fromBuyFlickDown = geo.resolveSnap(
        startProgress: 2.0,
        currentProgress: 1.6,
        velocity: 600.0,
      );
      expect(fromBuyFlickDown.shouldDismiss, isFalse);
      expect(fromBuyFlickDown.targetLayer, equals(ProductViewLayers.descriptionLayer));
    });
  });
}
