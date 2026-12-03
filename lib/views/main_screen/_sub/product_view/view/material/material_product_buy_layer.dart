import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/material_shimering_place_holder.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/driver/product_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/view/material/layer_size_reporter.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/widget_factory.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class MaterialProductBuyLayer extends StatelessWidget {
  final ProductViewLayout layout;
  final ProductLayerGeometry geometry;
  final VoidCallback onResetImageFieldPressed;
  final VoidCallback onAddFieldPressed;
  final VoidCallback onDeleteLastAddedItem;
  final VoidCallback onCartIconPressed;
  final VoidCallback onAddCartItemPressed;
  final bool isPageReady;
  final ProductViewLayers activeLayer;
  final double sheetProgress;
  final bool hasReachedDescriptionEnd;
  final VoidCallback onHeaderTapped;
  final ValueChanged<Size> onHeaderSizeChanged;
  final ValueChanged<Size> onFieldsSizeChanged;
  final Function(String, String) onUserInput;
  final Function(ScrollNotification) onScrollAction;
  const MaterialProductBuyLayer({
    super.key,
    required this.layout,
    required this.geometry,
    required this.onResetImageFieldPressed,
    required this.onAddFieldPressed,
    required this.onDeleteLastAddedItem,
    required this.onCartIconPressed,
    required this.onAddCartItemPressed,
    required this.onUserInput,
    required this.onScrollAction,
    required this.isPageReady,
    required this.activeLayer,
    required this.sheetProgress,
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
    final bool showBuyOverlay = activeLayer == ProductViewLayers.buyLayer || sheetProgress > 1.35;
    final bool canScrollFields = activeLayer == ProductViewLayers.buyLayer;
    final bool isHeaderTappable = activeLayer != ProductViewLayers.buyLayer;

    return Container(
      decoration: BoxDecoration(
        color: context.appColorScheme.surfaceContainer,
        borderRadius: BorderRadius.vertical(top: Radius.circular(layout.sheetTopRadius)),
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
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                padding: layout.fieldsPadding,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 180),
                                  child: Text(
                                    _headerLabel(context),
                                    key: ValueKey<String>(_headerLabel(context)),
                                    style: TextStyle(
                                      fontSize: layout.sectionHeaderFontSize,
                                      fontWeight: FontWeight.w700,
                                      color: context.appColorScheme.tertiary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (createBuyLayer)
                      Expanded(
                        child: NotificationListener<ScrollNotification>(
                          onNotification: (ScrollNotification notification) {
                            onScrollAction(notification);
                            return false;
                          },
                          child: SingleChildScrollView(
                            physics: canScrollFields
                                ? const ClampingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
                                : const NeverScrollableScrollPhysics(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                LayerSizeReporter(
                                  onSizeChanged: onFieldsSizeChanged,
                                  child: MaterialBuyLayerFields(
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
          if (isPageReady && showBuyOverlay)
            Positioned(
              top: 0,
              bottom: geometry.effectiveBottomInset + layout.padding / 2,
              left: layout.padding,
              right: layout.padding,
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

class MaterialBuyLayerFields extends StatelessWidget {
  final ProductViewLayout layout;
  final Function(String, String) onUserInput;
  const MaterialBuyLayerFields({
    super.key,
    required this.layout,
    required this.onUserInput,
  });

  @override
  Widget build(BuildContext context) {
    final fields = context.select<ProductViewCubit, List<BuyLayerFieldData>>(
      (cubit) => cubit.state.buyLayerFields,
    );
    final isAdmin = context.select<ProductViewCubit, bool>(
      (cubit) => cubit.state.isAdmin,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final field in fields)
          _BuyLayerFieldTile(
            field: field,
            isAdmin: isAdmin,
            onUserInput: onUserInput,
          ),
        if (fields.isEmpty)
          Padding(
            padding: EdgeInsets.all(layout.padding),
            child: MaterialShimeringPlaceHolder(
              width: double.maxFinite,
              height: layout.shimmerHeight,
              cornerRadius: layout.shimmerRadius,
              color: context.appColorScheme.surfaceContainerHigh,
            ),
          ),
        SizedBox(height: layout.fieldsBottomSpacer),
      ],
    );
  }
}

/// Renders one display-ready buy-layer field and, for admins, its overlay
/// controls. The bridge forwards the canonical EN field name so the cubit can
/// map the picked label (RU or EN) back to the EN key used by `priceImages`.
class _BuyLayerFieldTile extends StatelessWidget {
  final BuyLayerFieldData field;
  final bool isAdmin;
  final Function(String, String) onUserInput;
  const _BuyLayerFieldTile({
    required this.field,
    required this.isAdmin,
    required this.onUserInput,
  });

  @override
  Widget build(BuildContext context) {
    final isEn = context.select<GlobalLanguageCubit, bool>(
      (cubit) => cubit.state.isEn,
    );
    final fieldWidget = theAppWidgetBuilder(
      collectedDataBridge: (p0, p1) => onUserInput(field.canonicalFieldName, p1),
      context: context,
      fieldName: field.displayFieldName(isEn),
      handler: field.handler,
      priceImages: field.displayPriceImages(isEn),
      expectedData: field.displayOptions(isEn),
      fieldDescription: field.displayDescription(isEn),
      isCupertino: false,
    );
    if (!isAdmin) return fieldWidget;

    return Stack(
      children: [
        fieldWidget,
        Positioned(
          right: 3,
          child: Row(
            children: [
              if (field.isPriceImage)
                IconButton(
                  onPressed: () {
                    context.pushNamed(
                      'update_price_images_field_admin_panel_view',
                      pathParameters: {
                        'fieldId': field.id,
                        'productId': context.read<ProductViewCubit>().state.product!.id,
                      },
                    );
                  },
                  icon: Icon(Icons.price_change_rounded),
                  color: context.appColorScheme.errorContainer,
                ),
              Text(
                'Field\'s order - ${field.orderToDisplay}',
                style: TextStyle(
                  color: context.appColorScheme.errorContainer,
                ),
              ),
              IconButton(
                onPressed: () {
                  context.pushNamed(
                    'update_field_admin_panel_view',
                    pathParameters: {
                      'fieldId': field.id,
                      'productId': context.read<ProductViewCubit>().state.product!.id,
                    },
                  );
                },
                icon: Icon(Icons.settings),
                color: context.appColorScheme.errorContainer,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class MaterialBuyLayerButtonRow extends StatelessWidget {
  final ProductViewLayout layout;
  final VoidCallback onDeleteLastAddedItem;
  final VoidCallback onCartIconPressed;
  final VoidCallback onAddCartItemPressed;
  const MaterialBuyLayerButtonRow({
    super.key,
    required this.layout,
    required this.onDeleteLastAddedItem,
    required this.onCartIconPressed,
    required this.onAddCartItemPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: layout.buttonRowPadding,
      child: SizedBox(
        height: layout.buttonRowHeight,
        width: double.maxFinite,
        child: Builder(
          builder: (context) {
            final itemsCount = context.select<ProductViewCubit, int>(
              (cubit) => cubit.state.itemsInCart,
            );
            final isCartLoading = context.select<ProductViewCubit, bool>(
              (cubit) => cubit.state.isCartLoading,
            );
            return Row(
              children: [
                if (itemsCount > 0)
                  Padding(
                    padding: EdgeInsets.only(right: layout.padding),
                    child: FrostedContainer(
                      height: layout.tapTargetSize,
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(horizontal: layout.screenEdgePadding),
                      borderRadius: BorderRadius.circular(layout.pillRadius),
                      color: context.appColorScheme.primary,
                      border: FrostedBorderStyle.solid(
                        border: Border.all(color: context.appColorScheme.outline),
                      ),
                      child: Row(
                        children: [
                          isCartLoading
                              ? CircularProgressIndicator()
                              : IconButton(
                                  onPressed: onDeleteLastAddedItem,
                                  icon: Icon(
                                    Icons.exposure_minus_1_rounded,
                                    color: context.appColorScheme.onPrimary,
                                  ),
                                ),
                          VerticalDivider(width: layout.dividerWidth),
                          IconButton(
                            onPressed: onCartIconPressed,
                            icon: Badge(
                              backgroundColor: context.appColorScheme.onError,
                              textColor: context.appColorScheme.error,
                              label: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                transitionBuilder:
                                    (
                                      Widget child,
                                      Animation<double> animation,
                                    ) {
                                      return FadeTransition(
                                        opacity: animation,
                                        child: SlideTransition(
                                          position: Tween<Offset>(
                                            begin: const Offset(2, 0.0),
                                            end: Offset.zero,
                                          ).animate(animation),
                                          child: child,
                                        ),
                                      );
                                    },
                                child: Text(
                                  '$itemsCount',
                                  key: ValueKey<int>(itemsCount),
                                ),
                              ),
                              isLabelVisible: itemsCount > 0,
                              child: Icon(
                                color: context.appColorScheme.onPrimary,
                                Icons.shopping_cart_checkout_rounded,
                                size: layout.cartIconSize,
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
                      final tint = isEveryFieldSatisfied ? context.appColorScheme.primary : context.appColorScheme.onPrimary;
                      return FrostedContainer(
                        height: layout.tapTargetSize,
                        borderRadius: BorderRadius.circular(layout.pillRadius),
                        color: tint,
                        border: FrostedBorderStyle.solid(
                          border: Border.all(
                            color: tint.withValues(alpha: highGraphics ? .5 : .95),
                          ),
                        ),
                        child: ElevatedButton(
                          onPressed: onAddCartItemPressed,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            surfaceTintColor: Colors.transparent,
                            elevation: 0,
                            foregroundColor: isEveryFieldSatisfied
                                ? context.appColorScheme.onPrimary
                                : context.appColorScheme.primary,
                            minimumSize: Size(double.maxFinite, layout.tapTargetSize),
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(layout.pillRadius),
                            ),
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

class MaterialBuyLayerCostDisplay extends StatelessWidget {
  final ProductViewLayout layout;
  final VoidCallback onResetImageFieldPressed;
  final VoidCallback onAddFieldPressed;
  const MaterialBuyLayerCostDisplay({
    super.key,
    required this.layout,
    required this.onResetImageFieldPressed,
    required this.onAddFieldPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: layout.costDisplayPadding,
      child: Row(
        children: [
          Spacer(),
          if (context.read<ProductViewCubit>().state.isAdmin)
            Row(
              children: [
                IconButton(
                  onPressed: onResetImageFieldPressed,
                  icon: Icon(
                    Icons.price_check_rounded,
                    color: context.appColorScheme.errorContainer,
                  ),
                ),
                IconButton(
                  onPressed: onAddFieldPressed,
                  icon: Icon(
                    Icons.add,
                    color: context.appColorScheme.errorContainer,
                  ),
                ),
              ],
            ),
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
              final tint = isPlaceholder ? context.appColorScheme.surfaceContainerHigh : context.appColorScheme.onPrimary;
              final rim = isPlaceholder
                  ? context.appColorScheme.surfaceContainer.withValues(alpha: highGraphics ? .5 : .95)
                  : context.appColorScheme.onPrimary;
              return FrostedContainer(
                height: layout.priceDisplayHeight,
                width: layout.priceDisplayWidth,
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(horizontal: layout.screenEdgePadding),
                borderRadius: BorderRadius.circular(layout.pillRadius),
                color: tint,
                border: FrostedBorderStyle.solid(border: Border.all(color: rim)),
                child: Text(
                  formattedPrice,
                  overflow: .clip,
                  style: TextStyle(color: context.appColorScheme.primary),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
