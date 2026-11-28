import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/cart_item_model.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/material_shimering_place_holder.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/crab_order_model.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showMaterialOrderDetailsDialog({
  required BuildContext context,
  required CrabOrder order,
  required Function(String) onSupportSendMessagePressed,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => MaterialOrderDetails(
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
  final Function(String) onSupportSendMessagePressed;
  final CrabOrder order;
  const MaterialOrderDetails({
    super.key,
    required this.order,
    required this.onSupportSendMessagePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: .circular(24)),
      child: Container(
        margin: .all(4),
        height: 360,
        width: MediaQuery.widthOf(context) - 16,
        child: Column(
          spacing: 4,
          crossAxisAlignment: .start,
          children: [
            Card(
              color: context.appColorScheme.surfaceContainerLowest,
              margin: .all(0),
              shape: RoundedRectangleBorder(borderRadius: .circular(20)),
              child: Container(
                padding: const .symmetric(horizontal: 16, vertical: 4),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: .start,
                          children: [
                            Text(
                              order.orderDate,
                              style: const TextStyle(fontWeight: .w600),
                            ),
                            Text(
                              '${context.l10n.order}: ${order.orderIdToDisplay}',
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () {
                            onSupportSendMessagePressed(
                              'The user requested help on order: \n ${order.orderId}',
                            );
                            context.pop();
                          },
                          icon: Row(
                            children: [
                              Text(
                                context.l10n.support,
                                style: TextStyle(
                                  fontWeight: .w500,
                                  color: context.appColorScheme.onPrimaryContainer,
                                ),
                              ),
                              Icon(
                                Icons.send_rounded,
                                color: context.appColorScheme.onPrimaryContainer,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisAlignment: .spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: .start,
                            children: [
                              Text(context.l10n.delivered),
                              Text(' ${order.amountOfDeliveredItems}'),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: .start,
                            children: [
                              Text(context.l10n.products),
                              Text(' ${order.amountOfItems}'),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: .start,
                            children: [
                              Text(context.l10n.orderPrice),
                              Text(' \$${order.orderPrice}'),
                            ],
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
                  borderRadius: .circular(20),
                ),
                // height: 244,
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: .all(12),
                      sliver: SliverList.builder(
                        itemCount: order.items.length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: .only(bottom: 4),
                            width: 288,
                            child: Row(
                              crossAxisAlignment: .start,
                              mainAxisAlignment: .spaceBetween,
                              children: [
                                Container(
                                  margin: .only(top: 8),
                                  height: 40,
                                  width: 40,
                                  decoration: BoxDecoration(
                                    borderRadius: .circular(8),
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
                                      width: 40,
                                      height: 40,
                                      cornerRadius: 8,
                                      color: context.appColorScheme.surfaceContainerHigh,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: .symmetric(
                                      horizontal: 16.0,
                                      vertical: 4,
                                    ),
                                    child: Column(
                                      crossAxisAlignment: .start,
                                      children: [
                                        Text(
                                          order.itemsToProductMap.values.toList()[index].name,
                                        ),
                                        Text(
                                          '${order.items[index].checkoutPrice}',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: context.appColorScheme.primary,
                                            fontWeight: .w600,
                                          ),
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            color: context.appColorScheme.surfaceContainerHigh,
                                            borderRadius: .circular(10),
                                          ),
                                          padding: .all(4),
                                          child: Text(
                                            generateDetails(order.items[index]),
                                            style: TextStyle(fontSize: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    onSupportSendMessagePressed(
                                      'The user requested help on order: \n ${order.orderId} about ${order.items[index].id} (${order.items[index].productName})',
                                    );
                                    context.pop();
                                  },
                                  icon: Row(
                                    children: [
                                      Text(
                                        context.l10n.support,
                                        style: TextStyle(
                                          fontWeight: .w500,
                                          color: context.appColorScheme.onPrimaryContainer,
                                        ),
                                      ),
                                      Icon(
                                        Icons.send_rounded,
                                        color: context.appColorScheme.onPrimaryContainer,
                                      ),
                                    ],
                                  ),
                                ),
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
