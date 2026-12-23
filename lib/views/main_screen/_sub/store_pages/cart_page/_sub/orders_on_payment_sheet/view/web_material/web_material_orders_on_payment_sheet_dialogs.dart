import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/cart_item_model.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/pending_order_model.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/utilities.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_cubit.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showWebMaterialPendingOrderDetailsDialog({
  required BuildContext context,
  required PendingOrder order,
  required List<Product> products,
  required OrdersOnPaymentSheetLayout layout,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => _WebPendingOrderDetailsDialog(
      order: order,
      products: products,
      layout: layout,
    ),
  );
}

class _WebPendingOrderDetailsDialog extends StatelessWidget {
  final PendingOrder order;
  final List<Product> products;
  final OrdersOnPaymentSheetLayout layout;

  const _WebPendingOrderDetailsDialog({
    required this.order,
    required this.products,
    required this.layout,
  });

  @override
  Widget build(BuildContext context) {
    final maxDialogHeight = math.min(
      layout.dialogMaxHeight,
      MediaQuery.sizeOf(context).height * 0.85,
    );

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: context.appColorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(layout.dialogCornerRadius),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: layout.dialogWidth,
          maxHeight: maxDialogHeight,
        ),
        child: Padding(
          padding: layout.dialogOuterMargin,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: layout.dialogSectionGap,
            children: [
              Card(
                color: context.appColorScheme.surfaceContainerLowest,
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(layout.dialogInnerCornerRadius),
                ),
                child: Padding(
                  padding: layout.dialogHeaderPadding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: layout.dialogSectionGap / 2,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (order.cartItems.isNotEmpty)
                                  Text(
                                    dateConversion(order.cartItems.last.createdAt.toString()),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: layout.dialogHeaderFontSize,
                                      color: context.appColorScheme.onSurface,
                                    ),
                                  ),
                                Text(
                                  '${context.l10n.order}: ${_shortPaymentId(order.paymentId)}',
                                  style: TextStyle(
                                    fontSize: layout.dialogHeaderFontSize,
                                    color: context.appColorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            tooltip: context.l10n.close,
                            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: layout.dialogSectionGap,
                        runSpacing: layout.dialogSectionGap / 2,
                        children: [
                          Text(
                            '${context.l10n.products} ${order.cartItems.length}',
                            style: TextStyle(
                              fontSize: layout.dialogHeaderFontSize,
                              color: context.appColorScheme.onSurface,
                            ),
                          ),
                          Text(
                            '${context.l10n.orderPrice} \$${order.totalPrice}',
                            style: TextStyle(
                              fontSize: layout.dialogHeaderFontSize,
                              color: context.appColorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Flexible(
                child: Container(
                  decoration: BoxDecoration(
                    color: context.appColorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(layout.dialogInnerCornerRadius),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: layout.dialogListPadding,
                    itemCount: order.cartItems.length,
                    separatorBuilder: (context, index) => SizedBox(height: layout.dialogSectionGap),
                    itemBuilder: (context, index) {
                      final item = order.cartItems[index];
                      return _WebPendingOrderItemTile(
                        item: item,
                        product: _findProduct(products, item.productId),
                        layout: layout,
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WebPendingOrderItemTile extends StatelessWidget {
  final CartItem item;
  final Product? product;
  final OrdersOnPaymentSheetLayout layout;

  const _WebPendingOrderItemTile({
    required this.item,
    required this.product,
    required this.layout,
  });

  @override
  Widget build(BuildContext context) {
    final details = _formatPurchaseDetails(item);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(top: layout.dialogSectionGap / 2),
          height: layout.dialogThumbnailSize,
          width: layout.dialogThumbnailSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(layout.dialogThumbnailCornerRadius),
          ),
          clipBehavior: Clip.antiAlias,
          child: product == null
              ? Container(
                  color: context.appColorScheme.onInverseSurface,
                  alignment: Alignment.center,
                  child: Text(
                    context.l10n.emptyKey,
                    style: TextStyle(fontSize: layout.dialogDetailsFontSize),
                  ),
                )
              : CachedNetworkImage(
                  imageUrl: ImageUrl.productTiny(product!.imageUrl),
                  fit: BoxFit.cover,
                  errorWidget: (context, error, stackTrace) => Container(
                    color: context.appColorScheme.onInverseSurface,
                    alignment: Alignment.center,
                    child: Text(
                      context.l10n.emptyKey,
                      style: TextStyle(fontSize: layout.dialogDetailsFontSize),
                    ),
                  ),
                  placeholder: (context, url) => ShimeringPlaceHolderDriver(
                    width: layout.dialogThumbnailSize,
                    height: layout.dialogThumbnailSize,
                    cornerRadius: layout.dialogThumbnailCornerRadius,
                    color: context.appColorScheme.surfaceContainerHigh,
                  ),
                ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: layout.orderCardPadding.left,
              vertical: layout.dialogSectionGap / 2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: layout.dialogSectionGap / 3,
              children: [
                Text(
                  item.productName,
                  style: TextStyle(
                    fontSize: layout.orderCardFontSize,
                    color: context.appColorScheme.onSurface,
                  ),
                ),
                Text(
                  '${item.checkoutPrice}',
                  style: TextStyle(
                    fontSize: layout.dialogPriceFontSize,
                    color: context.appColorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (details.isNotEmpty)
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: context.appColorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(layout.dialogInnerCornerRadius),
                    ),
                    padding: layout.dialogOuterMargin,
                    child: Text(
                      details,
                      style: TextStyle(
                        fontSize: layout.dialogDetailsFontSize,
                        color: context.appColorScheme.onSurface,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Product? _findProduct(List<Product> products, String productId) {
  for (final product in products) {
    if (product.id == productId) {
      return product;
    }
  }
  return null;
}

String _formatPurchaseDetails(CartItem cartItem) {
  final buffer = StringBuffer();
  for (final key in cartItem.purchaseData.keys) {
    buffer.writeln('$key: ${cartItem.purchaseData[key]}');
  }
  return buffer.toString().trimRight();
}

String _shortPaymentId(String paymentId) {
  return paymentId.length > 7 ? paymentId.substring(0, 7) : paymentId;
}
