import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/layer_size_reporter.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/description_wrapper/description_wrapper_driver.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/driver/product_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialProductDescriptionLayer extends StatelessWidget {
  final Function(ScrollNotification) onScrollAction;
  final ProductViewLayout layout;
  final ProductLayerGeometry geometry;
  final bool isPageReady;
  final ProductViewLayers activeLayer;
  final Animation<double> sheetProgress;
  final ScrollController scrollController;
  final VoidCallback onHeaderTapped;
  final ValueChanged<Size> onHeaderSizeChanged;
  final ValueChanged<Size> onBodySizeChanged;

  const WebMaterialProductDescriptionLayer({
    super.key,
    required this.onScrollAction,
    required this.layout,
    required this.geometry,
    required this.isPageReady,
    required this.activeLayer,
    required this.sheetProgress,
    required this.scrollController,
    required this.onHeaderTapped,
    required this.onHeaderSizeChanged,
    required this.onBodySizeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final product = context.read<ProductViewCubit>().state.product;
    if (product == null) return const SizedBox.shrink();

    final isEn = context.select<GlobalLanguageCubit, bool>(
      (cubit) => cubit.state.isEn,
    );
    final description = isEn ? product.descriptionEng : product.descriptionRu;
    final canScrollDescription = activeLayer == ProductViewLayers.descriptionLayer;
    final isHeaderTappable = activeLayer == ProductViewLayers.groundLayer || activeLayer == ProductViewLayers.buyLayer;
    final colorScheme = context.appColorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayerSizeReporter(
                  onSizeChanged: onHeaderSizeChanged,
                  child: Semantics(
                    button: isHeaderTappable,
                    header: true,
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        onTap: isHeaderTappable ? onHeaderTapped : null,
                        mouseCursor: isHeaderTappable ? SystemMouseCursors.click : SystemMouseCursors.basic,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(layout.sheetTopRadius),
                        ),
                        hoverColor: colorScheme.onSurface.withValues(alpha: 0.05),
                        focusColor: colorScheme.onSurface.withValues(alpha: 0.08),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: layout.tapTargetSize),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: layout.dragHandleVerticalPadding,
                                ),
                                child: Container(
                                  width: layout.dragHandleWidth,
                                  height: layout.dragHandleHeight,
                                  decoration: BoxDecoration(
                                    color: colorScheme.outline.withValues(alpha: 0.4),
                                    borderRadius: BorderRadius.circular(layout.dragHandleHeight / 2),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: layout.descriptionHeaderPadding,
                                child: Text(
                                  product.name,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: colorScheme.primaryFixedDim,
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
                  ),
                ),
                if (isPageReady)
                  Expanded(
                    child: FadeTransition(
                      opacity: _SheetFadeOutAnimation(sheetProgress),
                      child: RepaintBoundary(
                        child: NotificationListener<ScrollNotification>(
                          onNotification: (notification) {
                            onScrollAction(notification);
                            return false;
                          },
                          child: SingleChildScrollView(
                            controller: scrollController,
                            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                            physics: canScrollDescription
                                ? const ClampingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
                                : const NeverScrollableScrollPhysics(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LayerSizeReporter(
                                  onSizeChanged: onBodySizeChanged,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    spacing: layout.padding,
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
                      colorScheme.outline.withValues(alpha: 0.6),
                      colorScheme.outline.withValues(alpha: 0.3),
                      Colors.transparent,
                      Colors.transparent,
                    ],
                    width: layout.gradientBorderWidth,
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(layout.sheetTopRadius),
                    topRight: Radius.circular(layout.sheetTopRadius),
                  ),
                  outlineColor: colorScheme.outline,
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

class _SheetFadeOutAnimation extends Animation<double> {
  final Animation<double> _progress;

  _SheetFadeOutAnimation(this._progress);

  @override
  void addListener(VoidCallback listener) => _progress.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => _progress.removeListener(listener);

  @override
  void addStatusListener(AnimationStatusListener listener) => _progress.addStatusListener(listener);

  @override
  void removeStatusListener(AnimationStatusListener listener) => _progress.removeStatusListener(listener);

  @override
  AnimationStatus get status => _progress.status;

  @override
  double get value {
    final progress = _progress.value;
    if (progress <= 1.0) return 1.0;
    if (progress >= 2.0) return 0.0;
    return 2.0 - progress;
  }
}
