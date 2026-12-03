import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/hero_flight_observer.dart';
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

              return GestureDetector(
                behavior: HitTestBehavior.translucent,
                onVerticalDragStart: (_) => onSheetDragStart(),
                onVerticalDragUpdate: (details) => onSheetDragUpdate(details.delta.dy),
                onVerticalDragEnd: (details) => onSheetDragEnd(details.primaryVelocity ?? 0.0),
                onVerticalDragCancel: onSheetDragCancel,
                child: AnimatedBuilder(
                  animation: Listenable.merge([sheetProgress, isDraggingSheet]),
                  builder: (context, _) {
                    final stop = geometry.interpolate(sheetProgress.value);
                    final bool isImmediate =
                        isDraggingSheet.value ||
                        sheetProgress.status == AnimationStatus.forward ||
                        sheetProgress.status == AnimationStatus.reverse;
                    final Duration animDuration = isImmediate ? Duration.zero : const Duration(milliseconds: 180);
                    final double heroHeight = isPageReady
                        ? geometry.heroHeightFor(stop.descTop)
                        : geometry.heroHeightFor(geometry.ground.descTop);

                    return Stack(
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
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
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.zero,
                                      clipBehavior: Clip.antiAlias,
                                      child: AnimatedContainer(
                                        duration: animDuration,
                                        curve: Curves.easeOutCubic,
                                        width: layout.pageWidth,
                                        height: heroHeight,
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
                                            height: heroHeight,
                                            cornerRadius: 0,
                                            color: context.appColorScheme.surfaceContainerHigh,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            Expanded(
                              child: Container(
                                color: context.appColorScheme.surfaceContainerLow,
                              ),
                            ),
                          ],
                        ),
                        AnimatedPositioned(
                          top: isPageReady ? stop.descTop : geometry.ground.buyTop,
                          bottom: 0,
                          left: 0,
                          right: 0,
                          duration: animDuration,
                          curve: Curves.easeOutCubic,
                          child: MaterialProductDescriptionLayer(
                            layout: layout,
                            geometry: geometry,
                            isPageReady: isPageReady,
                            activeLayer: activeLayer,
                            buyOpenProgress: ((sheetProgress.value - 1.0) / 1.0).clamp(0.0, 1.0),
                            scrollController: descriptionScrollController,
                            onHeaderTapped: onDescriptionHeaderTapped,
                            onScrollAction: onDescriptionScroll,
                            onHeaderSizeChanged: onDescHeaderSizeChanged,
                            onBodySizeChanged: onDescBodySizeChanged,
                          ),
                        ),
                        AnimatedPositioned(
                          top: isPageReady ? stop.buyTop : geometry.viewportHeight,
                          bottom: 0,
                          left: 0,
                          right: 0,
                          duration: animDuration,
                          curve: Curves.easeOutCubic,
                          child: MaterialProductBuyLayer(
                            layout: layout,
                            geometry: geometry,
                            isPageReady: isPageReady,
                            activeLayer: activeLayer,
                            sheetProgress: sheetProgress.value,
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
                        ),
                      ],
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
