import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppLayoutConfig', () {
    test('keeps default phone-width constants unchanged', () {
      const config = AppLayoutConfig();
      expect(config.minWidth, 320.0);
      expect(config.maxWidth, 600.0);
      expect(config.fallbackWidth, 390.0);
    });
  });

  group('AppLayoutState', () {
    test('derives exact Android metrics for a phone width', () {
      const config = AppLayoutConfig();
      final layout = AppLayoutState.fromMetrics(rawWidth: 390.0, topPadding: 24.0, bottomPadding: 16.0, config: config);

      expect(layout.width, 390.0);
      expect(layout.topPadding, 24.0);
      expect(layout.bottomPadding, 16.0);
      expect(layout.standardPadding, closeTo(390.0 * config.standardPaddingCoeff, 1e-9));
      expect(layout.screenEdgePadding, closeTo(390.0 * config.screenEdgePaddingCoeff, 1e-9));
      expect(layout.cornerRadius, closeTo(390.0 * config.cornerRadiusCoeff, 1e-9));
      expect(layout.tinyFontSize, closeTo(390.0 * config.tinyFontCoeff, 1e-9));
      expect(layout.smallFontSize, closeTo(390.0 * config.smallFontCoeff, 1e-9));
      expect(layout.mediumFontSize, closeTo(390.0 * config.mediumFontCoeff, 1e-9));
      expect(layout.bigFontSize, closeTo(390.0 * config.bigFontCoeff, 1e-9));
      expect(layout.largeFontSize, closeTo(390.0 * config.largeFontCoeff, 1e-9));
      expect(layout.appBarHeight, closeTo(390.0 * config.appBarHeightCoeff, 1e-9));
      expect(layout.appBarTopPadding, closeTo(24.0 + 390.0 * config.appBarTopPaddingCoeff, 1e-9));
      expect(layout.navBarHeight, closeTo(390.0 * config.navBarHeightCoeff, 1e-9));
      expect(layout.navBarBottomPadding, closeTo(16.0 + 390.0 * config.navBarBottomPaddingCoeff, 1e-9));
      expect(layout.pageTopPadding, closeTo(layout.appBarTopPadding + layout.appBarHeight, 1e-9));
      expect(layout.pageBottomPadding, closeTo(layout.navBarBottomPadding + layout.navBarHeight, 1e-9));
    });

    test('clamps narrow widths up to minWidth and wide widths down to maxWidth', () {
      final narrow = AppLayoutState.fromMetrics(rawWidth: 200.0);
      expect(narrow.width, 320.0);

      final wide = AppLayoutState.fromMetrics(rawWidth: 1200.0);
      expect(wide.width, 600.0);
    });

    test('uses minWidth for non-finite raw widths', () {
      expect(AppLayoutState.fromMetrics(rawWidth: double.nan).width, 320.0);
      expect(AppLayoutState.fromMetrics(rawWidth: double.infinity).width, 320.0);
      expect(AppLayoutState.fromMetrics(rawWidth: double.negativeInfinity).width, 320.0);
    });

    test('sanitizes negative, NaN and infinite paddings to zero', () {
      for (final double padding in [double.nan, double.infinity, double.negativeInfinity, -10.0]) {
        final layout = AppLayoutState.fromMetrics(rawWidth: 390.0, topPadding: padding, bottomPadding: padding);
        expect(layout.topPadding, 0.0);
        expect(layout.bottomPadding, 0.0);
        expect(layout.appBarTopPadding.isFinite, isTrue);
        expect(layout.pageTopPadding.isFinite, isTrue);
        expect(layout.navBarBottomPadding.isFinite, isTrue);
        expect(layout.pageBottomPadding.isFinite, isTrue);
      }
    });

    test('initial uses fallbackWidth and zero insets', () {
      final layout = AppLayoutState.initial();
      expect(layout.width, 390.0);
      expect(layout.topPadding, 0.0);
      expect(layout.bottomPadding, 0.0);
    });

    test('innerCornerRadius handles NaN and clamps to valid range', () {
      final layout = AppLayoutState.fromMetrics(rawWidth: 390.0);
      expect(layout.innerCornerRadius(double.nan, double.nan), 0.0);
      expect(layout.innerCornerRadius(0.0, layout.cornerRadius * 2), layout.cornerRadius);
      expect(layout.innerCornerRadius(layout.cornerRadius * 2), 0.0);
    });
  });

  group('AppLayoutCubit with injected reader', () {
    AppLayoutCubit createCubit(AppLayoutMetricsSnapshot? Function() reader) {
      return AppLayoutCubit(metricsReader: reader, observeBinding: false);
    }

    test('falls back to default state for null, zero, negative and NaN initial widths', () {
      for (final double? width in [null, 0.0, -1.0, double.nan, double.infinity]) {
        final cubit = createCubit(() => width == null ? null : (width: width, topPadding: 0.0, bottomPadding: 0.0));
        expect(cubit.state.width, 390.0);
        expect(cubit.state.topPadding, 0.0);
        cubit.close();
      }
    });

    test('ignores invalid updateMetrics widths without throwing or emitting', () async {
      final cubit = createCubit(() => (width: 390.0, topPadding: 0.0, bottomPadding: 0.0));
      final List<AppLayoutState> emitted = [];
      final sub = cubit.stream.listen(emitted.add);

      cubit.updateMetrics(rawWidth: 0.0);
      cubit.updateMetrics(rawWidth: -100.0);
      cubit.updateMetrics(rawWidth: double.nan);
      cubit.updateMetrics(rawWidth: double.infinity);
      cubit.updateMetrics(rawWidth: double.negativeInfinity);

      await Future<void>.delayed(Duration.zero);
      expect(emitted, isEmpty);
      expect(cubit.state.width, 390.0);

      await sub.cancel();
      await cubit.close();
    });

    test('orientation flip and desktop resizes above maxWidth emit expected states only', () async {
      double? width = 390.0;
      double height = 844.0;
      final cubit = createCubit(() {
        if (width == null) return null;
        return (width: width, topPadding: 44.0, bottomPadding: 34.0);
      });
      final List<double> emittedWidths = [];
      final sub = cubit.stream.listen((state) => emittedWidths.add(state.width));

      // Orientation flip to landscape: 844 clamps to maxWidth.
      width = height;
      cubit.didChangeMetrics();
      // Desktop resize above maxWidth: both clamp to 600, no extra emission.
      width = 700.0;
      cubit.didChangeMetrics();
      width = 1200.0;
      cubit.didChangeMetrics();

      await Future<void>.delayed(Duration.zero);
      expect(emittedWidths, [600.0]);

      // Back to portrait.
      width = 390.0;
      cubit.didChangeMetrics();
      await Future<void>.delayed(Duration.zero);
      expect(emittedWidths, [600.0, 390.0]);

      await sub.cancel();
      await cubit.close();
    });

    test('syncFromPlatform is a safe no-op after close', () async {
      final cubit = createCubit(() => (width: 390.0, topPadding: 0.0, bottomPadding: 0.0));
      await cubit.close();
      expect(() => cubit.syncFromPlatform(), returnsNormally);
    });
  });

  group('AppLayoutCubit WidgetsBinding integration', () {
    testWidgets('recovers from initial zero-size web viewport', (tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = Size.zero;
      addTearDown(tester.view.reset);

      final cubit = AppLayoutCubit();
      addTearDown(cubit.close);
      expect(cubit.state.width, 390.0);

      tester.view.physicalSize = const Size(375.0, 667.0);
      cubit.didChangeMetrics();
      await tester.pump();

      expect(cubit.state.width, 375.0);
    });

    testWidgets('URL bar height changes and transient zero-height frames emit no extra states', (tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(375.0, 667.0);
      addTearDown(tester.view.reset);

      final cubit = AppLayoutCubit();
      addTearDown(cubit.close);
      expect(cubit.state.width, 375.0);

      final emitted = <AppLayoutState>[];
      final sub = cubit.stream.listen(emitted.add);
      addTearDown(sub.cancel);

      // Mobile browser URL bar collapse (height only).
      tester.view.physicalSize = const Size(375.0, 740.0);
      cubit.didChangeMetrics();
      // URL bar expand back.
      tester.view.physicalSize = const Size(375.0, 667.0);
      cubit.didChangeMetrics();
      // Transient collapsed frame during web load/hide.
      tester.view.physicalSize = const Size(375.0, 0.0);
      cubit.didChangeMetrics();
      await tester.pump();

      expect(emitted, isEmpty);
      expect(cubit.state.width, 375.0);
    });

    testWidgets('reads safe area viewPadding on viewport-fit cover', (tester) async {
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170.0, 2532.0);
      tester.view.viewPadding = const FakeViewPadding(top: 141.0, bottom: 102.0);
      addTearDown(tester.view.reset);

      final cubit = AppLayoutCubit();
      addTearDown(cubit.close);

      expect(cubit.state.width, 390.0);
      expect(cubit.state.topPadding, closeTo(47.0, 1e-9));
      expect(cubit.state.bottomPadding, closeTo(34.0, 1e-9));
    });
  });
}
