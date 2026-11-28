import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_fields_model.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/core/global_graphic_driver.dart';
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
                            ],
                          );
                  },
                ),
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    begin: .topCenter,
                    end: .bottomCenter,
                    colors: [
                      context.appColorScheme.outline.withValues(alpha: .6),
                      context.appColorScheme.outline.withValues(alpha: .3),
                      Colors.transparent,
                      Colors.transparent,
                    ],
                  ).createShader(bounds),
                  child: Container(
                    height: layout.gradientBarHeight,
                    decoration: BoxDecoration(
                      borderRadius: .circular(layout.sheetTopRadius),
                      border: .all(color: Colors.white, width: layout.gradientBorderWidth),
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
    fields.sort((a, b) => a.order.compareTo(b.order));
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
    for (var field in fields) {
      result.add(
        SliverToBoxAdapter(
          child: context.read<ProductViewCubit>().state.isAdmin
              ? Stack(
                  children: [
                    theAppWidgetBuilder(
                      collectedDataBridge: (p0, p1) => onUserInput(p0, p1),
                      context: context,
                      fieldName: field.fieldName,
                      handler: field.handler,
                      priceImages: field.priceImages,
                      expectedData: field.expectedData,
                      isCupertino: false,
                    ),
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
                            'Field\'s order - ${field.order}',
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
              : theAppWidgetBuilder(
                  collectedDataBridge: (p0, p1) => onUserInput(p0, p1),
                  context: context,
                  fieldName: field.fieldName,
                  handler: field.handler,
                  priceImages: field.priceImages,
                  expectedData: field.expectedData,
                  isCupertino: false,
                ),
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
            final highGraphics = context.select<GlobalGraphicBloc, bool>(
              (bloc) => bloc.state.highGraphics,
            );
            return Row(
              children: [
                if (itemsCount > 0)
                  Padding(
                    padding: EdgeInsets.only(right: layout.padding),
                    child: ClipRRect(
                      borderRadius: .circular(layout.pillRadius),
                      child: BackdropFilter(
                        enabled: highGraphics,
                        filter: .blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          height: layout.tapTargetSize,
                          alignment: .center,
                          padding: .only(left: layout.screenEdgePadding, right: layout.screenEdgePadding),
                          decoration: BoxDecoration(
                            color: context.appColorScheme.primary.withValues(
                              alpha: highGraphics ? .5 : .95,
                            ),
                            borderRadius: BorderRadius.circular(layout.pillRadius),
                            border: BoxBorder.all(
                              color: context.appColorScheme.outline,
                            ),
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
                    ),
                  ),
                Flexible(
                  child: ClipRRect(
                    borderRadius: .circular(layout.pillRadius),
                    child: BackdropFilter(
                      enabled: highGraphics,
                      filter: .blur(sigmaX: 12, sigmaY: 12),
                      child: Builder(
                        builder: (context) {
                          final isEveryFieldSatisfied = context.select<ProductViewCubit, bool>(
                            (cubit) => cubit.state.isEveryFieldSatisfied,
                          );
                          return ElevatedButton(
                            onPressed: onAddCartItemPressed,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isEveryFieldSatisfied
                                  ? context.appColorScheme.primary.withValues(
                                      alpha: highGraphics ? .5 : .95,
                                    )
                                  : context.appColorScheme.onPrimary.withValues(
                                      alpha: highGraphics ? .5 : .95,
                                    ),
                              foregroundColor: isEveryFieldSatisfied
                                  ? context.appColorScheme.onPrimary
                                  : context.appColorScheme.primary,
                              minimumSize: Size(double.maxFinite, layout.tapTargetSize),
                              side: BorderSide(
                                color: isEveryFieldSatisfied
                                    ? context.appColorScheme.primary.withValues(
                                        alpha: highGraphics ? .5 : .95,
                                      )
                                    : context.appColorScheme.onPrimary.withValues(
                                        alpha: highGraphics ? .5 : .95,
                                      ),
                              ),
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
                          );
                        },
                      ),
                    ),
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
    final highGraphics = context.select<GlobalGraphicBloc, bool>(
      (bloc) => bloc.state.highGraphics,
    );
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
          ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(layout.pillRadius),
            child: BackdropFilter(
              enabled: highGraphics,
              filter: .blur(sigmaX: 12, sigmaY: 12),
              child: Builder(
                builder: (context) {
                  final precalculatedPrice = context.select<ProductViewCubit, double>(
                    (cubit) => cubit.state.precalculatedPrice,
                  );
                  return Container(
                    height: layout.priceDisplayHeight,
                    width: layout.priceDisplayWidth,
                    alignment: .center,
                    padding: .only(left: layout.screenEdgePadding, right: layout.screenEdgePadding),
                    decoration: BoxDecoration(
                      color: precalculatedPrice == 0
                          ? context.appColorScheme.surfaceContainerHigh.withValues(alpha: highGraphics ? .5 : .95)
                          : context.appColorScheme.onPrimary.withValues(
                              alpha: highGraphics ? .5 : .95,
                            ),
                      borderRadius: BorderRadius.circular(layout.pillRadius),
                      border: BoxBorder.all(
                        color: precalculatedPrice == 0
                            ? context.appColorScheme.surfaceContainer.withValues(alpha: highGraphics ? .5 : .95)
                            : context.appColorScheme.onPrimary,
                      ),
                    ),
                    child: Text(
                      precalculatedPrice == 0 ? '--' : '\$$precalculatedPrice',
                      overflow: .clip,
                      style: TextStyle(color: context.appColorScheme.primary),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
