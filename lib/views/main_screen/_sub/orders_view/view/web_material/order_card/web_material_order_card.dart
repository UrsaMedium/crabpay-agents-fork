import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/crab_order_model.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialOrderCard extends StatelessWidget {
  final OrdersViewLayout layout;
  final CrabOrder crabOrder;
  final Function(String) onSupportSendMessagePressed;
  final VoidCallback onOrederCardPressed;

  const WebMaterialOrderCard({
    super.key,
    required this.layout,
    required this.crabOrder,
    required this.onSupportSendMessagePressed,
    required this.onOrederCardPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;

    return Padding(
      padding: EdgeInsets.only(top: layout.cardTopSpacing),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Card(
          color: colorScheme.surfaceContainerLowest,
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(layout.cardCornerRadius)),
          child: InkWell(
            onTap: onOrederCardPressed,
            borderRadius: BorderRadius.circular(layout.cardCornerRadius),
            hoverColor: colorScheme.onSurface.withValues(alpha: .04),
            focusColor: colorScheme.primary.withValues(alpha: .08),
            child: Padding(
              padding: layout.cardInnerPadding,
              child: Column(
                spacing: layout.cardSectionSpacing,
                children: [
                  Container(
                    margin: EdgeInsets.only(bottom: layout.cardHeaderBottomMargin),
                    padding: layout.cardHeaderPadding,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(layout.cardInnerCornerRadius),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                crabOrder.orderDate,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: layout.cardTitleFontSize,
                                ),
                              ),
                              Text(
                                '${context.l10n.order}: ${crabOrder.orderIdToDisplay}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
                              tooltip: context.l10n.support.trim(),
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
                                    context.l10n.support.trim(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: layout.cardMetaFontSize,
                                      color: colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                  SizedBox(width: layout.cardImageSpacing),
                                  isMessageSending
                                      ? SizedBox.square(
                                          dimension: layout.cardIconSize,
                                          child: Padding(
                                            padding: EdgeInsets.all(layout.cardIconSize * .15),
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          ),
                                        )
                                      : Icon(
                                          Icons.send_rounded,
                                          size: layout.cardIconSize,
                                          color: colorScheme.onPrimaryContainer,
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
                    child: _WebMaterialOrderCardImages(
                      layout: layout,
                      images: crabOrder.itemsToImagesMap.values.toList(),
                    ),
                  ),
                  Padding(
                    padding: layout.cardStatsPadding,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: _OrderCardStat(
                            label: context.l10n.delivered,
                            value: '${crabOrder.amountOfDeliveredItems}',
                            layout: layout,
                          ),
                        ),
                        Expanded(
                          child: _OrderCardStat(
                            label: context.l10n.products,
                            value: '${crabOrder.amountOfItems}',
                            layout: layout,
                          ),
                        ),
                        Expanded(
                          child: _OrderCardStat(
                            label: context.l10n.orderPrice,
                            value: '\$${crabOrder.orderPrice.toStringAsFixed(2)}',
                            layout: layout,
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
      ),
    );
  }
}

class _OrderCardStat extends StatelessWidget {
  final String label;
  final String value;
  final OrdersViewLayout layout;

  const _OrderCardStat({
    required this.label,
    required this.value,
    required this.layout,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: layout.cardMetaFontSize),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: layout.cardStatValueFontSize),
        ),
      ],
    );
  }
}

class _WebMaterialOrderCardImages extends StatelessWidget {
  final OrdersViewLayout layout;
  final List<String> images;

  const _WebMaterialOrderCardImages({required this.layout, required this.images});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final visibleImages = images.length > 6 ? images.sublist(0, 6) : images;

    return Wrap(
      spacing: layout.cardImageSpacing,
      runSpacing: layout.cardImageSpacing,
      children: [
        for (final image in visibleImages)
          Container(
            height: layout.cardThumbnailSize,
            width: layout.cardThumbnailSize,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(layout.cardThumbnailCornerRadius),
            ),
            clipBehavior: Clip.antiAlias,
            child: CachedNetworkImage(
              imageUrl: ImageUrl.productTiny(image),
              fit: BoxFit.cover,
              errorWidget: (context, error, stackTrace) => Container(
                color: colorScheme.surfaceContainerHighest,
                alignment: Alignment.center,
                child: Text(
                  context.l10n.emptyKey,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: layout.cardMoreBadgeFontSize,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              placeholder: (context, url) => ShimeringPlaceHolderDriver(
                width: layout.cardThumbnailSize,
                height: layout.cardThumbnailSize,
                cornerRadius: layout.cardThumbnailCornerRadius,
                color: colorScheme.surfaceContainerHigh,
              ),
            ),
          ),
        if (images.length > 6)
          Container(
            margin: EdgeInsets.symmetric(horizontal: layout.cardImagesHorizontalMargin / 2),
            alignment: Alignment.center,
            height: layout.cardMoreBadgeHeight,
            width: layout.cardMoreBadgeWidth,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(layout.cardMoreBadgeCornerRadius),
            ),
            child: Text(
              '+${images.length - 6}',
              style: TextStyle(fontSize: layout.cardMoreBadgeFontSize),
            ),
          ),
      ],
    );
  }
}
