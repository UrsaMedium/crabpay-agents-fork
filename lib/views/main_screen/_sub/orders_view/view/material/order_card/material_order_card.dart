import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/material_shimering_place_holder.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/crab_order_model.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MaterialOrderCard extends StatelessWidget {
  final OrdersViewLayout layout;
  final CrabOrder crabOrder;
  final Function(String) onSupportSendMessagePressed;
  final VoidCallback onOrederCardPressed;
  const MaterialOrderCard({
    super.key,
    required this.layout,
    required this.onSupportSendMessagePressed,
    required this.crabOrder,
    required this.onOrederCardPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: layout.cardTopSpacing),
      child: GestureDetector(
        onTap: onOrederCardPressed,
        child: Card(
          color: context.appColorScheme.surfaceContainerLowest,
          margin: .all(0),
          shape: RoundedRectangleBorder(borderRadius: .circular(layout.cardCornerRadius)),
          child: Padding(
            padding: layout.cardInnerPadding,
            child: Column(
              spacing: layout.cardSectionSpacing,
              children: [
                Container(
                  margin: EdgeInsets.only(bottom: layout.cardHeaderBottomMargin),
                  padding: layout.cardHeaderPadding,
                  decoration: BoxDecoration(
                    color: context.appColorScheme.surfaceContainerLow,
                    borderRadius: .circular(layout.cardInnerCornerRadius),
                  ),
                  child: Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: .start,
                          children: [
                            Text(
                              crabOrder.orderDate,
                              style: TextStyle(
                                fontWeight: .w600,
                                fontSize: layout.cardTitleFontSize,
                              ),
                            ),
                            Text(
                              '${context.l10n.order}: ${crabOrder.orderIdToDisplay}',
                              style: TextStyle(fontSize: layout.cardMetaFontSize),
                            ),
                          ],
                        ),
                      ),
                      Builder(
                        builder: (context) {
                          final isMessageSending = context.select<OrdersViewCubit, bool>(
                            (cubit) => cubit.state.isSupportMessageSending,
                          );
                          return IconButton(
                            constraints: BoxConstraints(
                              minWidth: layout.minTapTargetSize,
                              minHeight: layout.minTapTargetSize,
                            ),
                            onPressed: isMessageSending
                                ? null
                                : () => onSupportSendMessagePressed(
                                    'The user requested help on order: \n ${crabOrder.orderId}',
                                  ),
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
                                isMessageSending
                                    ? CircularProgressIndicator()
                                    : Icon(
                                        Icons.send_rounded,
                                        size: layout.cardIconSize,
                                        color: context.appColorScheme.onPrimaryContainer,
                                      ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(horizontal: layout.cardImagesHorizontalMargin),
                  child: _MaterialCustomWidgetRowOfImages(
                    layout: layout,
                    images: crabOrder.itemsToImagesMap.values.toList(),
                  ),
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
                              ' ${crabOrder.amountOfDeliveredItems}',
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
                              ' ${crabOrder.amountOfItems}',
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
                              ' \$${crabOrder.orderPrice}',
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
      ),
    );
  }
}

class _MaterialCustomWidgetRowOfImages extends StatelessWidget {
  final OrdersViewLayout layout;
  final List<String> images;
  const _MaterialCustomWidgetRowOfImages({required this.layout, required this.images});

  List<Widget> _rowOfImages(BuildContext context) {
    List<Widget> result = [];
    for (var image in images.length > 5 ? images.getRange(0, 6) : images) {
      result.add(
        Container(
          height: layout.cardThumbnailSize,
          width: layout.cardThumbnailSize,
          decoration: BoxDecoration(borderRadius: .circular(layout.cardThumbnailCornerRadius)),
          clipBehavior: .antiAlias,
          child: CachedNetworkImage(
            imageUrl: ImageUrl.productTiny(image),
            fit: .cover,
            errorWidget: (context, error, stackTrace) => Container(
              color: context.appColorScheme.onInverseSurface,
              alignment: Alignment.center,
              child: Text(context.l10n.emptyKey),
            ),
            placeholder: (context, url) => MaterialShimeringPlaceHolder(
              width: layout.cardThumbnailSize,
              height: layout.cardThumbnailSize,
              cornerRadius: layout.cardThumbnailCornerRadius,
              color: context.appColorScheme.surfaceContainerHigh,
            ),
          ),
        ),
      );
    }
    if (images.length > 5) {
      result.add(
        Container(
          margin: .symmetric(horizontal: layout.cardImagesHorizontalMargin / 2),
          alignment: .center,
          height: layout.cardMoreBadgeHeight,
          width: layout.cardMoreBadgeWidth,
          decoration: BoxDecoration(
            color: context.appColorScheme.surfaceContainerHighest,
            borderRadius: .circular(layout.cardMoreBadgeCornerRadius),
          ),
          child: Text(
            '+${images.length - 6}',
            style: TextStyle(fontSize: layout.cardMoreBadgeFontSize),
          ),
        ),
      );
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: layout.cardImageSpacing,
      runSpacing: layout.cardImageSpacing,
      children: _rowOfImages(context),
    );
  }
}
