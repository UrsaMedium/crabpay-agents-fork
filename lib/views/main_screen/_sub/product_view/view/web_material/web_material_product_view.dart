import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/hero_flight_observer.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/driver/product_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/view/web_material/web_material_product_buy_layer.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/view/web_material/web_material_product_description_layer.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/view/web_material/web_material_product_view_appbar.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialProductView extends StatelessWidget {
  final String tag;
  final ProductViewLayout layout;
  final Animation<double> sheetProgress;
  final ValueListenable<bool> isDraggingSheet;
  final VoidCallback onBackButtonPressed;
  final VoidCallback onFavoritePressed;
  final VoidCallback onDeleteLastAddedItem;
  final VoidCallback onCartIconPressed;
  final VoidCallback onAddCartItemPressed;
  final Function(String, String) onUserInput;
  final VoidCallback onPageTransitionEnd;
  final VoidCallback onSheetDragStart;
  final ValueChanged<double> onSheetDragUpdate;
  final ValueChanged<double> onSheetDragEnd;
  final VoidCallback onSheetDragCancel;
  final VoidCallback onHeroTapped;
  final VoidCallback onDescriptionHeaderTapped;
  final VoidCallback onBuyHeaderTapped;
  final ScrollController descriptionScrollController;
  final Function(ScrollNotification) onDescriptionScroll;
  final Function(ScrollNotification) onBuyScroll;
  final void Function(double viewportHeight, double keyboardInset) onViewportMetricsChanged;
  final ValueChanged<Size> onDescHeaderSizeChanged;
  final ValueChanged<Size> onDescBodySizeChanged;
  final ValueChanged<Size> onBuyHeaderSizeChanged;
  final ValueChanged<Size> onBuyFieldsSizeChanged;

  const WebMaterialProductView({
    super.key,
    required this.tag,
    required this.layout,
    required this.sheetProgress,
    required this.isDraggingSheet,
    required this.onBackButtonPressed,
    required this.onFavoritePressed,
    required this.onDeleteLastAddedItem,
    required this.onCartIconPressed,
    required this.onAddCartItemPressed,
    required this.onUserInput,
    required this.onPageTransitionEnd,
    required this.onSheetDragStart,
    required this.onSheetDragUpdate,
    required this.onSheetDragEnd,
    required this.onSheetDragCancel,
    required this.onHeroTapped,
    required this.onDescriptionHeaderTapped,
    required this.onBuyHeaderTapped,
    required this.descriptionScrollController,
    required this.onDescriptionScroll,
    required this.onBuyScroll,
    required this.onViewportMetricsChanged,
    required this.onDescHeaderSizeChanged,
    required this.onDescBodySizeChanged,
    required this.onBuyHeaderSizeChanged,
    required this.onBuyFieldsSizeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final colorScheme = context.appColorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: layout.pageWidth),
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          extendBody: true,
          extendBodyBehindAppBar: true,
          backgroundColor: colorScheme.surfaceContainerLow,
          appBar: WebMaterialProductViewAppbar(
            layout: layout,
            height: layout.appBarHeight + layout.padding,
            onBackButtonPressed: onBackButtonPressed,
            onFavoritePressed: onFavoritePressed,
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                onViewportMetricsChanged(constraints.maxHeight, keyboardInset);
              });

              final geometry = context.select<ProductViewCubit, ProductLayerGeometry>(
                (cubit) => cubit.state.geometry,
              );
              final isPageReady = context.select<ProductViewCubit, bool>(
                (cubit) => cubit.state.isPageReady,
              );
              final activeLayer = context.select<ProductViewCubit, ProductViewLayers>(
                (cubit) => cubit.state.layer,
              );
              final hasReachedDescriptionEnd = context.select<ProductViewCubit, bool>(
                (cubit) => cubit.state.hasReachedDescriptionEnd,
              );
              final imageUrl = context.read<ProductViewCubit>().state.product?.imageUrl;

              final double viewportHeight = geometry.viewportHeight;
              final double descriptionHeight = (viewportHeight - geometry.interpolate(1.0).descTop).clamp(
                0.0,
                viewportHeight,
              );
              final double buyHeight = (viewportHeight - geometry.buy.buyTop).clamp(
                0.0,
                viewportHeight,
              );
              final double buyOverlayHeight = (buyHeight - geometry.effectiveBottomInset - layout.padding / 2).clamp(
                0.0,
                viewportHeight,
              );

              final Widget heroSection = GestureDetector(
                onTap: activeLayer == ProductViewLayers.descriptionLayer ? onHeroTapped : null,
                child: HeroFlightObserverWithFallBack(
                  onHeroLanded: onPageTransitionEnd,
                  onHeroFlightStarted: () {},
                  builder: (context, onFlightStarted, onHeroFlightEnd) => Hero(
                    tag: tag,
                    createRectTween: (begin, end) => MaterialRectArcTween(begin: begin, end: end),
                    flightShuttleBuilder:
                        (
                          flightContext,
                          animation,
                          flightDirection,
                          fromHeroContext,
                          toHeroContext,
                        ) {
                          return HeroFlightObserver(
                            onFlightEnded: onHeroFlightEnd,
                            onFlightStarted: onFlightStarted,
                            child: toHeroContext.widget,
                          );
                        },
                    child: AnimatedBuilder(
                      animation: sheetProgress,
                      builder: (context, child) {
                        final stop = geometry.interpolate(sheetProgress.value);
                        final isInstant =
                            disableAnimations ||
                            isDraggingSheet.value ||
                            sheetProgress.status == AnimationStatus.forward ||
                            sheetProgress.status == AnimationStatus.reverse;
                        final double targetHeight = isPageReady
                            ? geometry.heroHeightFor(stop.descTop)
                            : geometry.heroHeightFor(geometry.ground.descTop);

                        return AnimatedContainer(
                          duration: isInstant ? Duration.zero : const Duration(milliseconds: 180),
                          curve: Curves.easeOutCubic,
                          width: double.infinity,
                          height: targetHeight,
                          child: child,
                        );
                      },
                      child: RepaintBoundary(
                        child: imageUrl == null
                            ? Container(
                                color: colorScheme.onInverseSurface,
                                alignment: Alignment.center,
                                child: Text(context.l10n.emptyKey),
                              )
                            : CachedNetworkImage(
                                imageUrl: ImageUrl.productLarge(imageUrl),
                                fit: BoxFit.cover,
                                errorWidget: (context, url, error) => Container(
                                  color: colorScheme.onInverseSurface,
                                  alignment: Alignment.center,
                                  child: Text(context.l10n.emptyKey),
                                ),
                                placeholder: (context, url) => ShimeringPlaceHolderDriver(
                                  width: layout.pageWidth,
                                  height: geometry.heroHeightFor(geometry.ground.descTop),
                                  cornerRadius: 0,
                                  color: colorScheme.surfaceContainerHigh,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              );

              final Widget descriptionSheet = RepaintBoundary(
                child: WebMaterialProductDescriptionLayer(
                  layout: layout,
                  geometry: geometry,
                  isPageReady: isPageReady,
                  activeLayer: activeLayer,
                  sheetProgress: sheetProgress,
                  scrollController: descriptionScrollController,
                  onScrollAction: onDescriptionScroll,
                  onHeaderTapped: onDescriptionHeaderTapped,
                  onHeaderSizeChanged: onDescHeaderSizeChanged,
                  onBodySizeChanged: onDescBodySizeChanged,
                ),
              );

              final Widget buySheet = RepaintBoundary(
                child: WebMaterialProductBuyLayer(
                  layout: layout,
                  geometry: geometry,
                  isPageReady: isPageReady,
                  activeLayer: activeLayer,
                  hasReachedDescriptionEnd: hasReachedDescriptionEnd,
                  onDeleteLastAddedItem: onDeleteLastAddedItem,
                  onCartIconPressed: onCartIconPressed,
                  onAddCartItemPressed: onAddCartItemPressed,
                  onUserInput: onUserInput,
                  onScrollAction: onBuyScroll,
                  onHeaderTapped: onBuyHeaderTapped,
                  onHeaderSizeChanged: onBuyHeaderSizeChanged,
                  onFieldsSizeChanged: onBuyFieldsSizeChanged,
                ),
              );

              final Widget buyOverlay = Padding(
                padding: EdgeInsets.symmetric(horizontal: layout.padding),
                child: FrostedBackdropGroup(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      WebMaterialBuyLayerCostDisplay(layout: layout),
                      WebMaterialBuyLayerButtonRow(
                        layout: layout,
                        onDeleteLastAddedItem: onDeleteLastAddedItem,
                        onCartIconPressed: onCartIconPressed,
                        onAddCartItemPressed: onAddCartItemPressed,
                      ),
                    ],
                  ),
                ),
              );

              return GestureDetector(
                behavior: HitTestBehavior.translucent,
                onVerticalDragStart: (_) => onSheetDragStart(),
                onVerticalDragUpdate: (details) => onSheetDragUpdate(details.delta.dy),
                onVerticalDragEnd: (details) => onSheetDragEnd(details.primaryVelocity ?? 0),
                onVerticalDragCancel: onSheetDragCancel,
                child: Stack(
                  children: [
                    Column(
                      children: [
                        heroSection,
                        Expanded(
                          child: Container(color: colorScheme.surfaceContainerLow),
                        ),
                      ],
                    ),
                    _SheetSlide(
                      sheetProgress: sheetProgress,
                      isDraggingSheet: isDraggingSheet,
                      disableAnimations: disableAnimations,
                      height: descriptionHeight,
                      topFor: (progress) => isPageReady ? geometry.interpolate(progress).descTop : geometry.ground.buyTop,
                      child: descriptionSheet,
                    ),
                    _SheetSlide(
                      sheetProgress: sheetProgress,
                      isDraggingSheet: isDraggingSheet,
                      disableAnimations: disableAnimations,
                      height: buyHeight,
                      topFor: (progress) => isPageReady ? geometry.interpolate(progress).buyTop : viewportHeight,
                      child: buySheet,
                    ),
                    if (isPageReady)
                      AnimatedBuilder(
                        animation: sheetProgress,
                        builder: (context, child) {
                          final bool showOverlay = activeLayer == ProductViewLayers.buyLayer || sheetProgress.value > 1.35;
                          if (!showOverlay) return const SizedBox.shrink();
                          return child!;
                        },
                        child: _SheetSlide(
                          sheetProgress: sheetProgress,
                          isDraggingSheet: isDraggingSheet,
                          disableAnimations: disableAnimations,
                          height: buyOverlayHeight,
                          topFor: (progress) => geometry.interpolate(progress).buyTop,
                          child: buyOverlay,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SheetSlide extends StatefulWidget {
  final Animation<double> sheetProgress;
  final ValueListenable<bool> isDraggingSheet;
  final bool disableAnimations;
  final double height;
  final double Function(double progress) topFor;
  final Widget child;

  const _SheetSlide({
    required this.sheetProgress,
    required this.isDraggingSheet,
    required this.disableAnimations,
    required this.height,
    required this.topFor,
    required this.child,
  });

  @override
  State<_SheetSlide> createState() => _SheetSlideState();
}

class _SheetSlideState extends State<_SheetSlide> with SingleTickerProviderStateMixin {
  late final AnimationController _settle;
  double _from = 0.0;
  double _to = 0.0;

  double get _current => _from + (_to - _from) * Curves.easeOutCubic.transform(_settle.value);

  bool get _isImmediate =>
      widget.disableAnimations ||
      widget.isDraggingSheet.value ||
      widget.sheetProgress.status == AnimationStatus.forward ||
      widget.sheetProgress.status == AnimationStatus.reverse;

  @override
  void initState() {
    super.initState();
    _settle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      value: 1.0,
    );
    _from = _to = widget.topFor(widget.sheetProgress.value);
    widget.sheetProgress.addListener(_syncToProgress);
    widget.isDraggingSheet.addListener(_syncToProgress);
  }

  @override
  void didUpdateWidget(covariant _SheetSlide oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sheetProgress != widget.sheetProgress) {
      oldWidget.sheetProgress.removeListener(_syncToProgress);
      widget.sheetProgress.addListener(_syncToProgress);
    }
    if (oldWidget.isDraggingSheet != widget.isDraggingSheet) {
      oldWidget.isDraggingSheet.removeListener(_syncToProgress);
      widget.isDraggingSheet.addListener(_syncToProgress);
    }
    _syncToProgress();
  }

  @override
  void dispose() {
    widget.sheetProgress.removeListener(_syncToProgress);
    widget.isDraggingSheet.removeListener(_syncToProgress);
    _settle.dispose();
    super.dispose();
  }

  void _syncToProgress() {
    final double target = widget.topFor(widget.sheetProgress.value);
    if (_isImmediate) {
      _settle.stop();
      if (_current == target) return;
      _from = _to = target;
      _settle.value = 1.0;
      return;
    }
    if ((target - _to).abs() < 0.01) return;
    _from = _current;
    _to = target;
    _settle.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _settle,
        builder: (context, child) {
          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: double.infinity,
              height: widget.height,
              child: Transform.translate(
                offset: Offset(0, _current),
                child: child,
              ),
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}
