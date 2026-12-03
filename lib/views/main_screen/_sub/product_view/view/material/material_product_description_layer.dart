import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/drivers/description_wrapper_driver.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/driver/product_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/view/material/layer_size_reporter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MaterialProductDescriptionLayer extends StatelessWidget {
  final Function(ScrollNotification) onScrollAction;
  final ProductViewLayout layout;
  final ProductLayerGeometry geometry;
  final bool isPageReady;
  final ProductViewLayers activeLayer;
  final double buyOpenProgress;
  final ScrollController scrollController;
  final VoidCallback onHeaderTapped;
  final ValueChanged<Size> onHeaderSizeChanged;
  final ValueChanged<Size> onBodySizeChanged;

  const MaterialProductDescriptionLayer({
    super.key,
    required this.onScrollAction,
    required this.layout,
    required this.geometry,
    required this.isPageReady,
    required this.activeLayer,
    required this.buyOpenProgress,
    required this.scrollController,
    required this.onHeaderTapped,
    required this.onHeaderSizeChanged,
    required this.onBodySizeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final product = context.read<ProductViewCubit>().state.product!;
    final isEn = context.select<GlobalLanguageCubit, bool>((cubit) => cubit.state.isEn);
    final description = isEn ? product.descriptionEng : product.descriptionRu;
    final bool canScrollDescription = activeLayer == ProductViewLayers.descriptionLayer;
    final bool isHeaderTappable = activeLayer == ProductViewLayers.groundLayer || activeLayer == ProductViewLayers.buyLayer;

    return Container(
      decoration: BoxDecoration(
        color: context.appColorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(layout.sheetTopRadius),
          topRight: Radius.circular(layout.sheetTopRadius),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: layout.descriptionPadding,
            child: Column(
              children: [
                LayerSizeReporter(
                  onSizeChanged: onHeaderSizeChanged,
                  child: MouseRegion(
                    cursor: isHeaderTappable ? SystemMouseCursors.click : SystemMouseCursors.basic,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: isHeaderTappable ? onHeaderTapped : null,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: layout.dragHandleVerticalPadding),
                            child: Center(
                              child: Container(
                                width: layout.dragHandleWidth,
                                height: layout.dragHandleHeight,
                                decoration: BoxDecoration(
                                  color: context.appColorScheme.outline.withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(layout.dragHandleHeight / 2),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: layout.descriptionHeaderPadding,
                            child: Text(
                              product.name,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: context.appColorScheme.primaryFixedDim,
                                fontSize: layout.titleFontSize,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (isPageReady)
                  Expanded(
                    child: Opacity(
                      opacity: (1.0 - buyOpenProgress).clamp(0.0, 1.0),
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (ScrollNotification notification) {
                          onScrollAction(notification);
                          return false;
                        },
                        child: SingleChildScrollView(
                          controller: scrollController,
                          physics: canScrollDescription
                              ? const ClampingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
                              : const NeverScrollableScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LayerSizeReporter(
                                onSizeChanged: onBodySizeChanged,
                                child: Column(
                                  spacing: layout.padding,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.l10n.description,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: layout.sectionHeaderFontSize,
                                      ),
                                    ),
                                    DescriptionWrapperDriver(
                                      description: description,
                                      emptyFallback: context.l10n.somethingWentWrongWithDescription,
                                      bodyFontSize: layout.bodyFontSize,
                                      headingFontSize: layout.sectionHeaderFontSize,
                                      containerRadius: layout.cornerRadius,
                                      containerPadding: EdgeInsets.all(layout.padding),
                                      paragraphSpacing: layout.padding / 2,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: geometry.buyPeekHeight + layout.padding),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IgnorePointer(
            child: SizedBox(
              width: double.infinity,
              height: layout.gradientBarHeight,
              child: CustomPaint(
                painter: FrostedBorderPainter(
                  style: FrostedBorderStyle.gradient(
                    colors: [
                      context.appColorScheme.outline.withValues(alpha: .6),
                      context.appColorScheme.outline.withValues(alpha: .3),
                      Colors.transparent,
                      Colors.transparent,
                    ],
                    width: layout.gradientBorderWidth,
                  ),
                  borderRadius: BorderRadius.circular(layout.sheetTopRadius),
                  outlineColor: context.appColorScheme.outline,
                  config: FrostedEffectScope.maybeOf(context)?.config ?? const FrostedEffectConfig(),
                  textDirection: Directionality.of(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
