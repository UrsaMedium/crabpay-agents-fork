import 'dart:math' as math;

import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/cart_item_model.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/pending_order_model.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/cart_item_widget/cart_item_widget_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/cart_page/driver/cart_page_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialCartPageView extends StatelessWidget {
  final Future<void> Function() reFresher;
  final Function(CartItem) onACartItemDelete;
  final VoidCallback onBuyPressed;
  final VoidCallback onShowBottonSheet;

  const WebMaterialCartPageView({
    super.key,
    required this.onACartItemDelete,
    required this.onBuyPressed,
    required this.onShowBottonSheet,
    required this.reFresher,
  });

  @override
  Widget build(BuildContext context) {
    final layout = context.select<CartPageCubit, CartPageLayout>(
      (cubit) => cubit.state.layout,
    );
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: layout.pageWidth),
        child: Scaffold(
          body: Stack(
            clipBehavior: Clip.antiAlias,
            children: [
              Positioned.fill(
                child: RefreshIndicator(
                  edgeOffset: layout.topPadding,
                  onRefresh: reFresher,
                  child: _WebCartItemsList(
                    layout: layout,
                    onACartItemDelete: onACartItemDelete,
                  ),
                ),
              ),
              _WebBuyPanel(
                layout: layout,
                onBuyPressed: onBuyPressed,
                onShowBottonSheet: onShowBottonSheet,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WebCartItemsList extends StatelessWidget {
  final Function(CartItem) onACartItemDelete;
  final CartPageLayout layout;

  const _WebCartItemsList({
    required this.onACartItemDelete,
    required this.layout,
  });

  @override
  Widget build(BuildContext context) {
    final cartItemsToBuy = context.select<CartPageCubit, List<CartItem>?>(
      (cubit) => cubit.state.cartItemsTuBuy,
    );
    final products = context.select<CartPageCubit, List<Product>>(
      (cubit) => cubit.state.products,
    );
    final hasPendingOrders = context.select<CartPageCubit, bool>(
      (cubit) => (cubit.state.pendingOrder ?? []).isNotEmpty,
    );

    final productsById = {for (final product in products) product.id: product};

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        bottom: hasPendingOrders ? layout.listBottomPaddingWithPending : layout.listBottomPaddingWithoutPending,
      ),
      children: [
        Padding(
          padding: layout.titlePadding,
          child: Text(
            context.l10n.shoppingCart,
            textAlign: TextAlign.left,
            style: TextStyle(
              color: context.appColorScheme.primaryFixedDim,
              fontSize: layout.titleFontSize,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Padding(
          padding: layout.subtitlePadding,
          child: Text(
            context.l10n.confirmThePurchase,
            textAlign: TextAlign.left,
            style: TextStyle(fontSize: layout.subtitleFontSize),
          ),
        ),
        if (cartItemsToBuy == null)
          _WebCartLoadingList(layout: layout)
        else if (cartItemsToBuy.isEmpty)
          Center(
            child: Padding(
              padding: layout.emptyStatePadding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: layout.titleFontSize * 1.4,
                    color: context.appColorScheme.secondary,
                  ),
                  SizedBox(height: layout.padding),
                  Text(
                    context.l10n.heyYouHaven,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: context.appColorScheme.secondary,
                      fontSize: layout.emptyStateFontSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cartItemsToBuy.length,
            padding: EdgeInsets.only(top: layout.itemListTopPadding),
            shrinkWrap: true,
            itemBuilder: (context, index) {
              final item = cartItemsToBuy[index];
              final product = productsById[item.productId];
              if (product == null) {
                return const SizedBox.shrink();
              }
              return CartItemWidgetDriver(
                key: ValueKey(item.id),
                onACartItemDelete: onACartItemDelete,
                cartItem: item,
                product: product,
              );
            },
          ),
      ],
    );
  }
}

class _WebCartLoadingList extends StatelessWidget {
  final CartPageLayout layout;

  const _WebCartLoadingList({required this.layout});

  @override
  Widget build(BuildContext context) {
    final cardHeight = layout.itemImageSize + layout.itemInnerPadding * 2;
    return Padding(
      padding: EdgeInsets.only(
        top: layout.itemListTopPadding,
        left: layout.itemHorizontalPadding,
        right: layout.itemHorizontalPadding,
      ),
      child: Column(
        children: List.generate(3, (index) {
          return Padding(
            padding: EdgeInsets.only(bottom: layout.padding),
            child: ShimeringPlaceHolderDriver(
              width: layout.outerWidth,
              height: cardHeight,
              cornerRadius: layout.itemCornerRadius,
              color: context.appColorScheme.surfaceContainerHighest,
              shimeringColor: context.appColorScheme.outline,
              cycleLongevityFactor: 278 * 10,
            ),
          );
        }),
      ),
    );
  }
}

class _WebBuyPanel extends StatelessWidget {
  final VoidCallback onBuyPressed;
  final VoidCallback onShowBottonSheet;
  final CartPageLayout layout;

  const _WebBuyPanel({
    required this.onBuyPressed,
    required this.onShowBottonSheet,
    required this.layout,
  });

  @override
  Widget build(BuildContext context) {
    final pendingOrders = context.select<CartPageCubit, List<PendingOrder>>(
      (cubit) => cubit.state.pendingOrder ?? [],
    );
    final cartItemsToBuy = context.select<CartPageCubit, List<CartItem>?>(
      (cubit) => cubit.state.cartItemsTuBuy,
    );
    final totalPrice = context.select<CartPageCubit, double?>(
      (cubit) => cubit.state.totalPrice,
    );
    final isCheckingOut = context.select<CartPageCubit, bool>(
      (cubit) => cubit.state.isCheckingOut,
    );
    final buttonHeight = math.max(48.0, layout.buyPanelButtonHeight);

    return Positioned(
      bottom: layout.buyPanelBottomOffset,
      right: layout.buyPanelHorizontalInset,
      left: layout.buyPanelHorizontalInset,
      child: FrostedContainer(
        borderRadius: BorderRadius.circular(layout.buyPanelCornerRadius),
        padding: layout.buyPanelContentPadding,
        color: context.appColorScheme.surfaceContainerHigh,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: layout.buyPanelTotalRowPadding,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.total,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: layout.buyPanelTotalFontSize,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (totalPrice == null)
                    ShimeringPlaceHolderDriver(
                      width: layout.buyPanelTotalFontSize * 3.5,
                      height: layout.buyPanelTotalFontSize * 1.2,
                      cornerRadius: layout.padding / 2,
                      color: context.appColorScheme.surfaceContainerHighest,
                      shimeringColor: context.appColorScheme.outline,
                      cycleLongevityFactor: 278 * 10,
                    )
                  else
                    Text(
                      '$totalPrice',
                      style: TextStyle(
                        fontSize: layout.buyPanelTotalFontSize,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: layout.buyPanelButtonHorizontalPadding,
              child: ElevatedButton(
                onPressed: (isCheckingOut || cartItemsToBuy == null || cartItemsToBuy.isEmpty) ? null : onBuyPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.appColorScheme.primary,
                  foregroundColor: context.appColorScheme.onPrimary,
                  minimumSize: Size(double.infinity, buttonHeight),
                ),
                child: isCheckingOut
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: context.appColorScheme.primary,
                        ),
                      )
                    : Text(
                        context.l10n.checkout,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: layout.buyPanelButtonFontSize,
                        ),
                      ),
              ),
            ),
            if (pendingOrders.isNotEmpty)
              Padding(
                padding: layout.buyPanelPendingButtonPadding,
                child: ElevatedButton(
                  onPressed: onShowBottonSheet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.appColorScheme.primary,
                    foregroundColor: context.appColorScheme.onPrimary,
                    minimumSize: Size(double.infinity, buttonHeight),
                  ),
                  child: Text(
                    pendingOrders.length == 1
                        ? context.l10n.youHave1UnpaidOrder
                        : '${context.l10n.youHavenUnpaidOrdersSTART} ${pendingOrders.length} ${context.l10n.youHavenUnpaidOrdersEND}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: layout.buyPanelButtonFontSize,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
