import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_fields_model.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/material_shimering_place_holder.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/driver/product_cubit.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/widget_factory.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class MaterialProductBuyLayer extends StatelessWidget {
  final ProductViewLayout layout;
  final VoidCallback onResetImageFieldPressed;
  final VoidCallback onAddFieldPressed;
  final VoidCallback onDeleteLastAddedItem;
  final VoidCallback onCartIconPressed;
  final VoidCallback onAddCartItemPressed;
  final bool isPageReady;
  final Function(String, String) onUserInput;
  final Function(ScrollNotification) onScrollAction;
  const MaterialProductBuyLayer({
    super.key,
    required this.layout,
    required this.onResetImageFieldPressed,
    required this.onAddFieldPressed,
    required this.onDeleteLastAddedItem,
    required this.onCartIconPressed,
    required this.onAddCartItemPressed,
    required this.onUserInput,
    required this.onScrollAction,
    required this.isPageReady,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: context.read<ProductViewCubit>().state.buyLayerKey,
      decoration: BoxDecoration(
        color: context.appColorScheme.surfaceContainer,
        borderRadius: BorderRadius.vertical(top: .circular(layout.sheetTopRadius)),
      ),
      clipBehavior: .antiAlias,

      child: Column(
        mainAxisSize: .min,
        children: [
          if (isPageReady)
            Stack(
              children: [
                Builder(
                  builder: (context) {
                    final layer = context.select<ProductViewCubit, ProductViewLayers>(
                      (value) => value.state.layer,
                    );
                    final createBuyLayer = context.select<ProductViewCubit, bool>(
                      (cubit) => cubit.state.createBuyLayer,
                    );
                    return !createBuyLayer
                        ? Padding(
                            padding: layout.fieldsPadding,
                            child: Text(
                              context.l10n.readDescription,
                              style: TextStyle(
                                fontSize: layout.sectionHeaderFontSize,
                                fontWeight: .w700,
                                color: context.appColorScheme.tertiary,
                              ),
                            ),
                          )
                        : Stack(
                            alignment: .bottomCenter,
                            children: [
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxHeight: MediaQuery.heightOf(context) * .7,
                                ),
                                child: MaterialBuyLayerFields(
                                  layout: layout,
                                  layer: layer,
                                  onScrollAction: (p0) => onScrollAction(p0),
                                  onUserInput: (p0, p1) => onUserInput(p0, p1),
                                ),
                              ),
                              if (layer == ProductViewLayers.buyLayer)
                                Positioned(
                                  top: 0,
                                  bottom: layout.padding / 2,
                                  left: layout.padding,
                                  right: layout.padding,
                                  child: FrostedBackdropGroup(
                                    child: Column(
                                      mainAxisAlignment: .spaceBetween,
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
        ],
      ),
    );
  }
}

class MaterialBuyLayerFields extends StatelessWidget {
  final ProductViewLayout layout;
  final Function(String, String) onUserInput;
  final Function(ScrollNotification) onScrollAction;
  final ProductViewLayers layer;
  const MaterialBuyLayerFields({
    super.key,
    required this.layout,
    required this.onUserInput,
    required this.onScrollAction,
    required this.layer,
  });

  @override
  Widget build(BuildContext context) {
    final fields = context.select<ProductViewCubit, List<ProductField>>(
      (cubit) => cubit.state.productFields ?? [],
    );

    return NotificationListener(
      onNotification: (ScrollNotification notification) {
        onScrollAction(notification);

        return false;
      },
      child: CustomScrollView(
        shrinkWrap: true,
        slivers: _fieldSlivers(context, fields),
      ),
    );
  }

  List<Widget> _fieldSlivers(BuildContext context, List<ProductField> fields) {
    final sortedFields = [...fields]..sort((a, b) => a.orderToDisplay.compareTo(b.orderToDisplay));
    List<Widget> result = [
      SliverToBoxAdapter(
        child: Padding(
          padding: layout.fieldsPadding,
          child: Text(
            layer != ProductViewLayers.buyLayer ? context.l10n.readDescription : context.l10n.fillAllTheFields,
            style: TextStyle(
              fontSize: layout.sectionHeaderFontSize,
              fontWeight: .w700,
              color: context.appColorScheme.tertiary,
            ),
          ),
        ),
      ),
    ];
    for (var field in sortedFields) {
      result.add(
        SliverToBoxAdapter(
          child: context.read<ProductViewCubit>().state.isAdmin
              ? Stack(
                  children: [
                    _buildFieldWidget(context, field),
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
                )
              : _buildFieldWidget(context, field),
        ),
      );
    }
    if (fields.isEmpty) {
      result.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(layout.padding),
            child: MaterialShimeringPlaceHolder(
              width: double.maxFinite,
              height: layout.shimmerHeight,
              cornerRadius: layout.shimmerRadius,
              color: context.appColorScheme.surfaceContainerHigh,
            ),
          ),
        ),
      );
    }
    result.add(SliverToBoxAdapter(child: SizedBox(height: layout.fieldsBottomSpacer)));
    return result;
  }

  /// Builds one field widget. The RU label/options are rendered, while the
  /// bridge forwards the canonical EN [ProductField.fieldName] so the cubit can
  /// map the received RU label back to the EN key used by `priceImages`.
  Widget _buildFieldWidget(BuildContext context, ProductField field) {
    return theAppWidgetBuilder(
      collectedDataBridge: (p0, p1) => onUserInput(field.fieldName, p1),
      context: context,
      fieldName: _displayFieldName(field),
      handler: field.handler,
      priceImages: _displayPriceImages(field),
      expectedData: _displayOptions(field),
      isCupertino: false,
    );
  }

  String _displayFieldName(ProductField field) => field.fieldNameRu.isNotEmpty ? field.fieldNameRu : field.fieldName;

  /// RU option labels, falling back to the EN option key when no RU value is
  /// stored and to the price-image keys when there is no input list.
  List<String>? _displayOptions(ProductField field) {
    final inputList = field.fieldInputList;
    if (inputList == null || inputList.isEmpty) {
      return field.priceImages?.keys.toList();
    }
    return [
      for (final entry in inputList.entries) entry.value.isNotEmpty ? entry.value : entry.key,
    ];
  }

  /// Remaps `priceImages` from EN nominal keys to the RU labels rendered above,
  /// so each radio row shows its own price instead of `null`.
  Map<String, double>? _displayPriceImages(ProductField field) {
    final prices = field.priceImages;
    if (!field.isPriceImage || prices == null || prices.isEmpty) return null;
    final inputList = field.fieldInputList;
    if (inputList == null || inputList.isEmpty) return prices;

    final displayPrices = <String, double>{};
    for (final entry in inputList.entries) {
      final price = prices[entry.key];
      if (price == null) continue;
      displayPrices[entry.value.isNotEmpty ? entry.value : entry.key] = price;
    }
    return displayPrices.isEmpty ? null : displayPrices;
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
              final highGraphics = FrostedEffectScope.maybeOf(context)?.highGraphics ?? false;
              final isPlaceholder = precalculatedPrice == 0;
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
                  precalculatedPrice <= 0 ? '--' : _formatRubPrice(precalculatedPrice),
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

  /// Formats a RUB amount without trailing `.00` and with two decimals when a
  /// fractional part exists (e.g. `431 ₽`, `98.90 ₽`).
  String _formatRubPrice(double price) {
    final rounded = double.parse(price.toStringAsFixed(2));
    final isWhole = rounded == rounded.truncateToDouble();
    final value = isWhole ? rounded.toStringAsFixed(0) : rounded.toStringAsFixed(2);
    return '$value ₽';
  }
}
