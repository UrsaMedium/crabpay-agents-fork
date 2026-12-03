import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/hero_flight_observer.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/material_shimering_place_holder.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/driver/product_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/view/material/material_product_buy_layer.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/view/material/material_product_description_layer.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/view/material/material_product_view_appbar.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MaterialProductView extends StatelessWidget {
  final String tag;
  final ProductViewLayout layout;
  final Animation<double> sheetProgress;
  final ValueListenable<bool> isDraggingSheet;
  final VoidCallback onBackButtonPressed;
  final VoidCallback onAdminProductPanelPressed;
  final VoidCallback onFavoritePressed;
  final VoidCallback onResetImageFieldPressed;
  final VoidCallback onAddFieldPressed;
  final VoidCallback onDeleteLastAddedItem;
  final VoidCallback onCartIconPressed;
  final VoidCallback onAddCartItemPressed;
  final VoidCallback onPageTransitionEnd;
  final Function(String, String) onUserInput;
  final VoidCallback onSheetDragStart;
  final ValueChanged<double> onSheetDragUpdate;
  final ValueChanged<double> onSheetDragEnd;
  final VoidCallback onSheetDragCancel;
  final VoidCallback onHeroTapped;
  final VoidCallback onDescriptionHeaderTapped;
  final VoidCallback onBuyHeaderTapped;
  final Function(ScrollNotification) onDescriptionScroll;
  final Function(ScrollNotification) onBuyScroll;
  final void Function(double viewportHeight, double keyboardInset) onViewportMetricsChanged;
  final ValueChanged<Size> onDescHeaderSizeChanged;
  final ValueChanged<Size> onDescBodySizeChanged;
  final ValueChanged<Size> onBuyHeaderSizeChanged;
  final ValueChanged<Size> onBuyFieldsSizeChanged;
  final ScrollController descriptionScrollController;

  const MaterialProductView({
    super.key,
    required this.tag,
    required this.layout,
    required this.sheetProgress,
    required this.isDraggingSheet,
    required this.descriptionScrollController,
    required this.onBackButtonPressed,
    required this.onAdminProductPanelPressed,
    required this.onFavoritePressed,
    required this.onSheetDragStart,
    required this.onSheetDragUpdate,
    required this.onSheetDragEnd,
    required this.onSheetDragCancel,
    required this.onHeroTapped,
    required this.onDescriptionHeaderTapped,
    required this.onBuyHeaderTapped,
    required this.onDescriptionScroll,
    required this.onBuyScroll,
    required this.onViewportMetricsChanged,
    required this.onDescHeaderSizeChanged,
    required this.onDescBodySizeChanged,
    required this.onBuyHeaderSizeChanged,
    required this.onBuyFieldsSizeChanged,
    required this.onResetImageFieldPressed,
    required this.onAddFieldPressed,
    required this.onDeleteLastAddedItem,
    required this.onCartIconPressed,
    required this.onAddCartItemPressed,
    required this.onUserInput,
    required this.onPageTransitionEnd,
  });

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    return Center(
      child: SizedBox(
        width: layout.pageWidth,
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: context.appColorScheme.surfaceContainerLow,
          extendBody: true,
          extendBodyBehindAppBar: true,
          appBar: MaterialProductViewAppbar(
            height: layout.appBarHeight + layout.padding,
            layout: layout,
            onBackButtonPressed: onBackButtonPressed,
            onAdminProductPanelPressed: onAdminProductPanelPressed,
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

              // The sheets keep a constant height and are moved with a pure GPU
              // translation. Their heights are pinned to their deepest/settled
              // stops, so the scroll viewports (and therefore the scroll extents
              // used for the read gate) are unchanged when a stop is reached.
              final double descriptionHeight = (geometry.viewportHeight - geometry.description.descTop).clamp(
                0.0,
                geometry.viewportHeight,
              );
              final double buyHeight = (geometry.viewportHeight - geometry.buy.buyTop).clamp(
                0.0,
                geometry.viewportHeight,
              );
              final double buyOverlayHeight = (buyHeight - geometry.effectiveBottomInset - layout.padding / 2).clamp(
                0.0,
                geometry.viewportHeight,
              );

              final Widget heroSection = GestureDetector(
                onTap: activeLayer == ProductViewLayers.descriptionLayer ? onHeroTapped : null,
                child: HeroFlightObserverWithFallBack(
                  onHeroLanded: onPageTransitionEnd,
                  onHeroFlightStarted: () {},
                  builder: (context, onFlightStarted, onFlightEnded) {
                    return Hero(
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
                              onFlightStarted: onFlightStarted,
                              onFlightEnded: onFlightEnded,
                              child: toHeroContext.widget,
                            );
                          },
                      child: AnimatedBuilder(
                        animation: sheetProgress,
                        builder: (context, child) {
                          final stop = geometry.interpolate(sheetProgress.value);
                          final bool isImmediate =
                              isDraggingSheet.value ||
                              sheetProgress.status == AnimationStatus.forward ||
                              sheetProgress.status == AnimationStatus.reverse;
                          final Duration animDuration = isImmediate ? Duration.zero : const Duration(milliseconds: 180);
                          final double heroHeight = isPageReady
                              ? geometry.heroHeightFor(stop.descTop)
                              : geometry.heroHeightFor(geometry.ground.descTop);
                          return AnimatedContainer(
                            duration: animDuration,
                            curve: Curves.easeOutCubic,
                            width: layout.pageWidth,
                            height: heroHeight,
                            child: child,
                          );
                        },
                        child: RepaintBoundary(
                          child: CachedNetworkImage(
                            imageUrl: ImageUrl.productLarge(
                              context.read<ProductViewCubit>().state.product!.imageUrl,
                            ),
                            fit: BoxFit.cover,
                            errorWidget: (context, error, stackTrace) => Container(
                              color: context.appColorScheme.onInverseSurface,
                              alignment: Alignment.center,
                              child: Text(context.l10n.emptyKey),
                            ),
                            placeholder: (context, url) => MaterialShimeringPlaceHolder(
                              width: layout.pageWidth,
                              height: geometry.heroHeightFor(geometry.ground.descTop),
                              cornerRadius: 0,
                              color: context.appColorScheme.surfaceContainerHigh,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );

              final Widget descriptionSheet = RepaintBoundary(
                child: MaterialProductDescriptionLayer(
                  layout: layout,
                  geometry: geometry,
                  isPageReady: isPageReady,
                  activeLayer: activeLayer,
                  sheetProgress: sheetProgress,
                  scrollController: descriptionScrollController,
                  onHeaderTapped: onDescriptionHeaderTapped,
                  onScrollAction: onDescriptionScroll,
                  onHeaderSizeChanged: onDescHeaderSizeChanged,
                  onBodySizeChanged: onDescBodySizeChanged,
                ),
              );

              final Widget buySheet = RepaintBoundary(
                child: MaterialProductBuyLayer(
                  layout: layout,
                  geometry: geometry,
                  isPageReady: isPageReady,
                  activeLayer: activeLayer,
                  hasReachedDescriptionEnd: hasReachedDescriptionEnd,
                  onHeaderTapped: onBuyHeaderTapped,
                  onScrollAction: onBuyScroll,
                  onHeaderSizeChanged: onBuyHeaderSizeChanged,
                  onFieldsSizeChanged: onBuyFieldsSizeChanged,
                  onResetImageFieldPressed: onResetImageFieldPressed,
                  onAddFieldPressed: onAddFieldPressed,
                  onDeleteLastAddedItem: onDeleteLastAddedItem,
                  onCartIconPressed: onCartIconPressed,
                  onAddCartItemPressed: onAddCartItemPressed,
                  onUserInput: onUserInput,
                ),
              );

              final Widget buyOverlay = Padding(
                padding: EdgeInsets.symmetric(horizontal: layout.padding),
                child: FrostedBackdropGroup(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      MaterialBuyLayerCostDisplay(
                        layout: layout,
                        onAddFieldPressed: onAddFieldPressed,
                        onResetImageFieldPressed: onResetImageFieldPressed,
                      ),
                      MaterialBuyLayerButtonRow(
                        layout: layout,
                        onAddCartItemPressed: onAddCartItemPressed,
                        onCartIconPressed: onCartIconPressed,
                        onDeleteLastAddedItem: onDeleteLastAddedItem,
                      ),
                    ],
                  ),
                ),
              );

              return GestureDetector(
                behavior: HitTestBehavior.translucent,
                onVerticalDragStart: (_) => onSheetDragStart(),
                onVerticalDragUpdate: (details) => onSheetDragUpdate(details.delta.dy),
                onVerticalDragEnd: (details) => onSheetDragEnd(details.primaryVelocity ?? 0.0),
                onVerticalDragCancel: onSheetDragCancel,
                child: Stack(
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        heroSection,
                        Expanded(
                          child: Container(
                            color: context.appColorScheme.surfaceContainerLow,
                          ),
                        ),
                      ],
                    ),
                    _SheetSlide(
                      sheetProgress: sheetProgress,
                      isDraggingSheet: isDraggingSheet,
                      height: descriptionHeight,
                      topFor: (progress) => isPageReady ? geometry.interpolate(progress).descTop : geometry.ground.buyTop,
                      child: descriptionSheet,
                    ),
                    _SheetSlide(
                      sheetProgress: sheetProgress,
                      isDraggingSheet: isDraggingSheet,
                      height: buyHeight,
                      topFor: (progress) => isPageReady ? geometry.interpolate(progress).buyTop : geometry.viewportHeight,
                      child: buySheet,
                    ),
                    if (isPageReady)
                      AnimatedBuilder(
                        animation: sheetProgress,
                        child: buyOverlay,
                        builder: (context, child) {
                          final bool showBuyOverlay = activeLayer == ProductViewLayers.buyLayer || sheetProgress.value > 1.35;
                          if (!showBuyOverlay) return const SizedBox.shrink();
                          return _SheetSlide(
                            sheetProgress: sheetProgress,
                            isDraggingSheet: isDraggingSheet,
                            height: buyOverlayHeight,
                            topFor: (progress) => geometry.interpolate(progress).buyTop,
                            child: child!,
                          );
                        },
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

/// Positions a fixed-height sheet at the top offset resolved from the raw
/// [sheetProgress] value.
///
/// While the user drags or the controller is animating (`isDraggingSheet` or a
/// running controller), the offset follows the progress 1:1 through a pure
/// translation, so the child is neither rebuilt nor re-laid out per frame.
/// When the sheet is idle and its resolved offset changes (page reveal,
/// keyboard/metrics changes), it settles with the same 180 ms
/// [Curves.easeOutCubic] motion the previous `AnimatedPositioned` used.
class _SheetSlide extends StatefulWidget {
  const _SheetSlide({
    required this.sheetProgress,
    required this.isDraggingSheet,
    required this.height,
    required this.topFor,
    required this.child,
  });

  final Animation<double> sheetProgress;
  final ValueListenable<bool> isDraggingSheet;
  final double height;
  final double Function(double progress) topFor;
  final Widget child;

  @override
  State<_SheetSlide> createState() => _SheetSlideState();
}

class _SheetSlideState extends State<_SheetSlide> with SingleTickerProviderStateMixin {
  static const Duration _settleDuration = Duration(milliseconds: 180);

  late final AnimationController _settle = AnimationController(
    vsync: this,
    duration: _settleDuration,
    value: 1.0,
  );

  late double _from;
  late double _to;

  double get _current => _from + (_to - _from) * Curves.easeOutCubic.transform(_settle.value);

  bool get _isImmediate =>
      widget.isDraggingSheet.value ||
      widget.sheetProgress.status == AnimationStatus.forward ||
      widget.sheetProgress.status == AnimationStatus.reverse;

  @override
  void initState() {
    super.initState();
    final double target = widget.topFor(widget.sheetProgress.value);
    _from = target;
    _to = target;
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
      setState(() {
        _from = target;
        _to = target;
        _settle.value = 1.0;
      });
      return;
    }
    if (target == _to) return;
    setState(() {
      _from = _current;
      _to = target;
      _settle.forward(from: 0.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _settle,
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: double.infinity,
            height: widget.height,
            child: widget.child,
          ),
        ),
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0.0, _current),
            child: child,
          );
        },
      ),
    );
  }
}
