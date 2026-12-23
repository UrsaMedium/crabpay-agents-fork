import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/layer_size_reporter.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/widget_factory/widget_factory_driver.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/driver/product_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialProductBuyLayer extends StatelessWidget {
  final ProductViewLayout layout;
  final ProductLayerGeometry geometry;
  final VoidCallback onDeleteLastAddedItem;
  final VoidCallback onCartIconPressed;
  final VoidCallback onAddCartItemPressed;
  final Function(String, String) onUserInput;
  final Function(ScrollNotification) onScrollAction;
  final bool isPageReady;
  final ProductViewLayers activeLayer;
  final bool hasReachedDescriptionEnd;
  final VoidCallback onHeaderTapped;
  final ValueChanged<Size> onHeaderSizeChanged;
  final ValueChanged<Size> onFieldsSizeChanged;

  const WebMaterialProductBuyLayer({
    super.key,
    required this.layout,
    required this.geometry,
    required this.onDeleteLastAddedItem,
    required this.onCartIconPressed,
    required this.onAddCartItemPressed,
    required this.onUserInput,
    required this.onScrollAction,
    required this.isPageReady,
    required this.activeLayer,
    required this.hasReachedDescriptionEnd,
    required this.onHeaderTapped,
    required this.onHeaderSizeChanged,
    required this.onFieldsSizeChanged,
  });

  String _headerLabel(BuildContext context) {
    if (activeLayer == ProductViewLayers.buyLayer) {
      return context.l10n.fillAllTheFields;
    }
    if (hasReachedDescriptionEnd) {
      return context.l10n.dragUpOnceMore;
    }
    return context.l10n.readDescription;
  }

  @override
  Widget build(BuildContext context) {
    final canScrollFields = activeLayer == ProductViewLayers.buyLayer;
    final isHeaderTappable = activeLayer != ProductViewLayers.buyLayer;
    final colorScheme = context.appColorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(layout.sheetTopRadius),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (isPageReady)
            Builder(
              builder: (context) {
                final createBuyLayer = context.select<ProductViewCubit, bool>(
                  (cubit) => cubit.state.createBuyLayer,
                );
                final label = _headerLabel(context);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayerSizeReporter(
                      onSizeChanged: onHeaderSizeChanged,
                      child: Semantics(
                        button: isHeaderTappable,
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
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Center(
                                    child: Padding(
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
                                  ),
                                  Padding(
                                    padding: layout.fieldsPadding,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: AnimatedSwitcher(
                                            duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 180),
                                            layoutBuilder: (currentChild, previousChildren) {
                                              return Stack(
                                                alignment: Alignment.centerLeft,
                                                children: [
                                                  ...previousChildren,
                                                  ?currentChild,
                                                ],
                                              );
                                            },
                                            child: Text(
                                              label,
                                              key: ValueKey<String>(label),
                                              style: TextStyle(
                                                fontSize: layout.sectionHeaderFontSize,
                                                fontWeight: FontWeight.w700,
                                                color: colorScheme.tertiary,
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (isHeaderTappable)
                                          Icon(
                                            Icons.keyboard_arrow_up_rounded,
                                            color: colorScheme.tertiary,
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (createBuyLayer)
                      Expanded(
                        child: NotificationListener<ScrollNotification>(
                          onNotification: (notification) {
                            onScrollAction(notification);
                            return false;
                          },
                          child: SingleChildScrollView(
                            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                            physics: canScrollFields
                                ? const ClampingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
                                : const NeverScrollableScrollPhysics(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                LayerSizeReporter(
                                  onSizeChanged: onFieldsSizeChanged,
                                  child: WebMaterialBuyLayerFields(
                                    layout: layout,
                                    onUserInput: onUserInput,
                                  ),
                                ),
                                SizedBox(height: geometry.effectiveBottomInset),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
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

class WebMaterialBuyLayerFields extends StatelessWidget {
  final ProductViewLayout layout;
  final Function(String, String) onUserInput;

  const WebMaterialBuyLayerFields({
    super.key,
    required this.layout,
    required this.onUserInput,
  });

  @override
  Widget build(BuildContext context) {
    final fields = context.select<ProductViewCubit, List<BuyLayerFieldData>>(
      (cubit) => cubit.state.buyLayerFields,
    );

    return Padding(
      padding: layout.fieldsPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (fields.isEmpty)
            ShimeringPlaceHolderDriver(
              width: double.maxFinite,
              height: layout.shimmerHeight,
              cornerRadius: layout.shimmerRadius,
              color: context.appColorScheme.surfaceContainerHigh,
            )
          else
            ...fields.map(
              (field) => _WebBuyLayerFieldTile(
                field: field,
                onUserInput: onUserInput,
              ),
            ),
          SizedBox(height: layout.fieldsBottomSpacer),
        ],
      ),
    );
  }
}

class _WebBuyLayerFieldTile extends StatelessWidget {
  final BuyLayerFieldData field;
  final Function(String, String) onUserInput;

  const _WebBuyLayerFieldTile({
    required this.field,
    required this.onUserInput,
  });

  @override
  Widget build(BuildContext context) {
    final isEn = context.select<GlobalLanguageCubit, bool>(
      (cubit) => cubit.state.isEn,
    );

    return theAppWidgetBuilder(
      collectedDataBridge: (p0, p1) => onUserInput(field.canonicalFieldName, p1),
      context: context,
      fieldName: field.displayFieldName(isEn),
      handler: field.handler,
      priceImages: field.displayPriceImages(isEn),
      expectedData: field.displayOptions(isEn),
      fieldDescription: field.displayDescription(isEn),
      isCupertino: false,
    );
  }
}

class WebMaterialBuyLayerButtonRow extends StatelessWidget {
  final ProductViewLayout layout;
  final VoidCallback onDeleteLastAddedItem;
  final VoidCallback onCartIconPressed;
  final VoidCallback onAddCartItemPressed;

  const WebMaterialBuyLayerButtonRow({
    super.key,
    required this.layout,
    required this.onDeleteLastAddedItem,
    required this.onCartIconPressed,
    required this.onAddCartItemPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Padding(
      padding: layout.buttonRowPadding,
      child: SizedBox(
        height: layout.buttonRowHeight,
        width: double.infinity,
        child: Builder(
          builder: (context) {
            final itemsCount = context.select<ProductViewCubit, int>(
              (cubit) => cubit.state.itemsInCart,
            );
            final isCartLoading = context.select<ProductViewCubit, bool>(
              (cubit) => cubit.state.isCartLoading,
            );

            return Row(
              spacing: layout.padding,
              children: [
                if (itemsCount > 0)
                  FrostedContainer(
                    height: layout.tapTargetSize,
                    borderRadius: BorderRadius.circular(layout.pillRadius),
                    color: colorScheme.primary,
                    border: FrostedBorderStyle.solid(
                      border: Border.all(
                        color: colorScheme.outline.withValues(alpha: 0.5),
                        width: layout.gradientBorderWidth,
                      ),
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      borderRadius: BorderRadius.circular(layout.pillRadius),
                      clipBehavior: Clip.antiAlias,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: layout.tapTargetSize,
                            height: layout.tapTargetSize,
                            child: isCartLoading
                                ? Center(
                                    child: SizedBox(
                                      width: layout.cartIconSize * 0.75,
                                      height: layout.cartIconSize * 0.75,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: colorScheme.onPrimary,
                                      ),
                                    ),
                                  )
                                : IconButton(
                                    onPressed: onDeleteLastAddedItem,
                                    constraints: BoxConstraints.tightFor(
                                      width: layout.tapTargetSize,
                                      height: layout.tapTargetSize,
                                    ),
                                    padding: EdgeInsets.zero,
                                    style: IconButton.styleFrom(
                                      hoverColor: colorScheme.onPrimary.withValues(alpha: 0.12),
                                      focusColor: colorScheme.onPrimary.withValues(alpha: 0.16),
                                    ),
                                    icon: Icon(
                                      Icons.exposure_minus_1_rounded,
                                      color: colorScheme.onPrimary,
                                    ),
                                  ),
                          ),
                          VerticalDivider(
                            width: layout.dividerWidth,
                            color: colorScheme.onPrimary.withValues(alpha: 0.35),
                          ),
                          IconButton(
                            tooltip: context.l10n.shoppingCart,
                            onPressed: onCartIconPressed,
                            constraints: BoxConstraints.tightFor(
                              width: layout.tapTargetSize,
                              height: layout.tapTargetSize,
                            ),
                            padding: EdgeInsets.zero,
                            style: IconButton.styleFrom(
                              hoverColor: colorScheme.onPrimary.withValues(alpha: 0.12),
                              focusColor: colorScheme.onPrimary.withValues(alpha: 0.16),
                            ),
                            icon: Badge(
                              isLabelVisible: itemsCount > 0,
                              label: AnimatedSwitcher(
                                duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 250),
                                transitionBuilder: (child, animation) => FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(2, 0),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                ),
                                child: Text(
                                  '$itemsCount',
                                  key: ValueKey<int>(itemsCount),
                                ),
                              ),
                              child: Icon(
                                Icons.shopping_cart_checkout_rounded,
                                size: layout.cartIconSize,
                                color: colorScheme.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Flexible(
                  child: Builder(
                    builder: (context) {
                      final isEveryFieldSatisfied = context.select<ProductViewCubit, bool>(
                        (cubit) => cubit.state.isEveryFieldSatisfied,
                      );
                      final highGraphics = FrostedEffectScope.maybeOf(context)?.highGraphics ?? false;
                      final tint = isEveryFieldSatisfied ? colorScheme.primary : colorScheme.onPrimary;
                      final foreground = isEveryFieldSatisfied ? colorScheme.onPrimary : colorScheme.primary;

                      return FrostedContainer(
                        height: layout.tapTargetSize,
                        borderRadius: BorderRadius.circular(layout.pillRadius),
                        color: tint,
                        border: FrostedBorderStyle.solid(
                          border: Border.all(
                            color: tint.withValues(alpha: highGraphics ? 0.5 : 0.95),
                            width: layout.gradientBorderWidth,
                          ),
                        ),
                        child: ElevatedButton(
                          onPressed: onAddCartItemPressed,
                          style:
                              ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                surfaceTintColor: Colors.transparent,
                                elevation: 0,
                                foregroundColor: foreground,
                                minimumSize: Size(double.infinity, layout.tapTargetSize),
                                side: BorderSide.none,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(layout.pillRadius),
                                ),
                              ).copyWith(
                                overlayColor: WidgetStateProperty.resolveWith((states) {
                                  if (states.contains(WidgetState.hovered)) {
                                    return foreground.withValues(alpha: 0.08);
                                  }
                                  if (states.contains(WidgetState.focused) || states.contains(WidgetState.pressed)) {
                                    return foreground.withValues(alpha: 0.12);
                                  }
                                  return null;
                                }),
                              ),
                          child: Text(
                            context.l10n.addToCart,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: layout.buttonFontSize,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class WebMaterialBuyLayerCostDisplay extends StatelessWidget {
  final ProductViewLayout layout;

  const WebMaterialBuyLayerCostDisplay({
    super.key,
    required this.layout,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;

    return Padding(
      padding: layout.costDisplayPadding,
      child: Row(
        children: [
          const Spacer(),
          Builder(
            builder: (context) {
              final precalculatedPrice = context.select<ProductViewCubit, double>(
                (cubit) => cubit.state.precalculatedPrice,
              );
              final formattedPrice = context.select<ProductViewCubit, String>(
                (cubit) => cubit.state.formattedPrice,
              );
              final highGraphics = FrostedEffectScope.maybeOf(context)?.highGraphics ?? false;
              final isPlaceholder = precalculatedPrice <= 0;
              final tint = isPlaceholder ? colorScheme.surfaceContainerHigh : colorScheme.onPrimary;
              final rim = isPlaceholder
                  ? colorScheme.surfaceContainer.withValues(alpha: highGraphics ? 0.5 : 0.95)
                  : colorScheme.onPrimary;

              return FrostedContainer(
                height: layout.priceDisplayHeight,
                width: layout.priceDisplayWidth,
                padding: EdgeInsets.symmetric(horizontal: layout.screenEdgePadding),
                alignment: Alignment.center,
                borderRadius: BorderRadius.circular(layout.pillRadius),
                color: tint,
                border: FrostedBorderStyle.solid(
                  border: Border.all(
                    color: rim,
                    width: layout.gradientBorderWidth,
                  ),
                ),
                child: Text(
                  formattedPrice,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
