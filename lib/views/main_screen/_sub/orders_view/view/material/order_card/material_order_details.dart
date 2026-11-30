import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/cart_item_model.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/material_shimering_place_holder.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/crab_order_model.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showMaterialOrderDetailsDialog({
  required BuildContext context,
  required CrabOrder order,
  required OrdersViewLayout layout,
  required Function(String) onSupportSendMessagePressed,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => MaterialOrderDetails(
      layout: layout,
      order: order,
      onSupportSendMessagePressed: onSupportSendMessagePressed,
    ),
  );
}

String generateDetails(CartItem cartItem) {
  String result = '';
  for (var key in cartItem.purchaseData.keys) {
    result += '$key: ${cartItem.purchaseData[key]}\n';
  }
  return result.trimRight();
}

class MaterialOrderDetails extends StatelessWidget {
  final OrdersViewLayout layout;
  final Function(String) onSupportSendMessagePressed;
  final CrabOrder order;
  const MaterialOrderDetails({
    super.key,
    required this.layout,
    required this.order,
    required this.onSupportSendMessagePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: .circular(layout.dialogCornerRadius)),
      child: Container(
        margin: layout.dialogOuterMargin,
        constraints: BoxConstraints(
          maxWidth: layout.dialogWidth,
          maxHeight: layout.dialogMaxHeight,
        ),
        child: Column(
          spacing: layout.dialogSectionSpacing,
          crossAxisAlignment: .stretch,
          children: [
            Card(
              color: context.appColorScheme.surfaceContainerLowest,
              margin: .all(0),
              shape: RoundedRectangleBorder(borderRadius: .circular(layout.dialogInnerCornerRadius)),
              child: Container(
                padding: layout.cardHeaderPadding,
                child: Column(
                  children: [
                    Text(
                      order.orderDate,
                      style: TextStyle(
                        fontWeight: .w600,
                        fontSize: layout.cardTitleFontSize,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${context.l10n.order}: ${order.orderIdToDisplay}',
                            style: TextStyle(fontSize: layout.cardMetaFontSize),
                          ),
                        ),
                        IconButton(
                          constraints: BoxConstraints(
                            minWidth: layout.minTapTargetSize,
                            minHeight: layout.minTapTargetSize,
                          ),
                          onPressed: () {
                            onSupportSendMessagePressed(
                              'The user requested help on order: \n ${order.orderId}',
                            );
                            context.pop();
                          },
                          icon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                context.l10n.support,
                                style: TextStyle(
                                  fontWeight: .w500,
                                  fontSize: layout.cardMetaFontSize,
                                  color: context.appColorScheme.onPrimaryContainer,
                                ),
                              ),
                              Icon(
                                Icons.send_rounded,
                                size: layout.cardIconSize,
                                color: context.appColorScheme.onPrimaryContainer,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: layout.cardStatsPadding,
                      child: Row(
                        mainAxisAlignment: .spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: .start,
                              children: [
                                Text(
                                  context.l10n.delivered,
                                  style: TextStyle(fontSize: layout.cardMetaFontSize),
                                ),
                                Text(
                                  ' ${order.amountOfDeliveredItems}',
                                  style: TextStyle(fontSize: layout.cardStatValueFontSize),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: .start,
                              children: [
                                Text(
                                  context.l10n.products,
                                  style: TextStyle(fontSize: layout.cardMetaFontSize),
                                ),
                                Text(
                                  ' ${order.amountOfItems}',
                                  style: TextStyle(fontSize: layout.cardStatValueFontSize),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: .start,
                              children: [
                                Text(
                                  context.l10n.orderPrice,
                                  style: TextStyle(fontSize: layout.cardMetaFontSize),
                                ),
                                Text(
                                  ' \$${order.orderPrice}',
                                  style: TextStyle(fontSize: layout.cardStatValueFontSize),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Flexible(
              child: Container(
                decoration: BoxDecoration(
                  color: context.appColorScheme.surfaceContainerLow,
                  borderRadius: .circular(layout.dialogInnerCornerRadius),
                ),
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: layout.dialogListPadding,
                      sliver: SliverList.builder(
                        itemCount: order.items.length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: EdgeInsets.only(bottom: layout.dialogItemSpacing),
                            child: Column(
                              crossAxisAlignment: .start,
                              children: [
                                Text(
                                  order.itemsToProductMap.values.toList()[index].name,
                                  style: TextStyle(fontSize: layout.bodyFontSize),
                                ),
                                Row(
                                  crossAxisAlignment: .start,
                                  mainAxisAlignment: .spaceBetween,
                                  children: [
                                    Container(
                                      margin: layout.dialogItemImageMargin,
                                      height: layout.cardThumbnailSize,
                                      width: layout.cardThumbnailSize,
                                      decoration: BoxDecoration(
                                        borderRadius: .circular(layout.dialogItemImageCornerRadius),
                                      ),
                                      clipBehavior: .antiAlias,
                                      child: CachedNetworkImage(
                                        imageUrl:
                                            'https://deviantakuma.com/crabpay/images/products/${order.itemsToImagesMap.values.toList()[index]}.png',
                                        fit: .cover,
                                        errorWidget: (context, error, stackTrace) => Container(
                                          color: context.appColorScheme.onInverseSurface,
                                          alignment: Alignment.center,
                                          child: Text(context.l10n.emptyKey),
                                        ),
                                        placeholder: (context, url) => MaterialShimeringPlaceHolder(
                                          width: layout.cardThumbnailSize,
                                          height: layout.cardThumbnailSize,
                                          cornerRadius: layout.dialogItemImageCornerRadius,
                                          color: context.appColorScheme.surfaceContainerHigh,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: layout.dialogItemContentPadding,
                                        child: Column(
                                          crossAxisAlignment: .start,
                                          children: [
                                            Text(
                                              '${order.items[index].checkoutPrice}',
                                              style: TextStyle(
                                                fontSize: layout.priceFontSize,
                                                color: context.appColorScheme.primary,
                                                fontWeight: .w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      constraints: BoxConstraints(
                                        minWidth: layout.minTapTargetSize,
                                        minHeight: layout.minTapTargetSize,
                                      ),
                                      onPressed: () {
                                        onSupportSendMessagePressed(
                                          'The user requested help on order: \n ${order.orderId} about ${order.items[index].id} (${order.items[index].productName})',
                                        );
                                        context.pop();
                                      },
                                      icon: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            context.l10n.support,
                                            style: TextStyle(
                                              fontWeight: .w500,
                                              fontSize: layout.cardMetaFontSize,
                                              color: context.appColorScheme.onPrimaryContainer,
                                            ),
                                          ),
                                          Icon(
                                            Icons.send_rounded,
                                            size: layout.cardIconSize,
                                            color: context.appColorScheme.onPrimaryContainer,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  margin: .symmetric(vertical: layout.dialogItemSpacing),
                                  decoration: BoxDecoration(
                                    color: context.appColorScheme.surfaceContainerHigh,
                                    borderRadius: .circular(layout.detailsChipCornerRadius),
                                  ),
                                  padding: layout.detailsChipPadding,
                                  child: Text(
                                    generateDetails(order.items[index]),
                                    style: TextStyle(fontSize: layout.detailsChipFontSize),
                                  ),
                                ),
                                Divider()
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
