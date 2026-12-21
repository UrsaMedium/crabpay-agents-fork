import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/cart_item_model.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/material_shimering_place_holder.dart';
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
    // Resolve each image by its [CartItem] key once, instead of rebuilding the
    // map values list for every row.
    final List<String> itemImages = order.items.map((item) => order.itemsToImagesMap[item] ?? 'error').toList();

    return Dialog(
      backgroundColor: context.appColorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: context.appColorScheme.outline.withValues(alpha: .1),
          width: layout.dialogBorderWidth,
        ),
        borderRadius: .circular(layout.dialogCornerRadius),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: layout.dialogWidth,
          maxHeight: layout.dialogMaxHeight,
        ),
        padding: layout.dialogContentPadding,
        child: Column(
          mainAxisSize: .min,
          spacing: layout.dialogSectionSpacing,
          crossAxisAlignment: .stretch,
          children: [
            _OrderDetailsHeader(
              layout: layout,
              order: order,
              onSupportSendMessagePressed: onSupportSendMessagePressed,
            ),
            Flexible(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.appColorScheme.surfaceContainerLowest,
                  borderRadius: .circular(layout.dialogInnerCornerRadius),
                ),
                child: CustomScrollView(
                  shrinkWrap: true,
                  slivers: [
                    SliverPadding(
                      padding: layout.dialogListPadding,
                      sliver: SliverList.separated(
                        itemCount: order.items.length,
                        itemBuilder: (context, index) {
                          final item = order.items[index];
                          return _OrderItemTile(
                            layout: layout,
                            order: order,
                            item: item,
                            image: itemImages[index],
                            onSupportSendMessagePressed: onSupportSendMessagePressed,
                          );
                        },
                        separatorBuilder: (context, index) => Divider(
                          height: layout.dialogItemSpacing * 2,
                          thickness: 1,
                          color: context.appColorScheme.outlineVariant.withValues(alpha: .3),
                        ),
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

class _OrderDetailsHeader extends StatelessWidget {
  final OrdersViewLayout layout;
  final CrabOrder order;
  final Function(String) onSupportSendMessagePressed;
  const _OrderDetailsHeader({
    required this.layout,
    required this.order,
    required this.onSupportSendMessagePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .all(layout.dialogContentPadding.bottom),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: layout.dialogSectionSpacing,
        children: [
          Row(
            crossAxisAlignment: .start,
            mainAxisAlignment: .spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      '${context.l10n.order}: ${order.orderIdToDisplay}',
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: TextStyle(
                        fontWeight: .w700,
                        fontSize: layout.cardTitleFontSize,
                        color: context.appColorScheme.onSurface,
                      ),
                    ),
                    Text(
                      order.orderDate,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: TextStyle(
                        fontSize: layout.cardMetaFontSize,
                        color: context.appColorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: layout.dialogSectionSpacing),
              _OutlinedSupportButton(
                layout: layout,
                onPressed: () {
                  onSupportSendMessagePressed(
                    'The user requested help on order: \n ${order.orderId}',
                  );
                  context.pop();
                },
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: _OrderStatColumn(
                  layout: layout,
                  label: context.l10n.delivered,
                  value: '${order.amountOfDeliveredItems}',
                ),
              ),
              Expanded(
                child: _OrderStatColumn(
                  layout: layout,
                  label: context.l10n.products,
                  value: '${order.amountOfItems}',
                ),
              ),
              Expanded(
                child: _OrderStatColumn(
                  layout: layout,
                  label: context.l10n.orderPrice,
                  value: '\$${order.orderPrice.toStringAsFixed(2)}',
                  isHighlighted: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderStatColumn extends StatelessWidget {
  final OrdersViewLayout layout;
  final String label;
  final String value;
  final bool isHighlighted;
  const _OrderStatColumn({
    required this.layout,
    required this.label,
    required this.value,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: layout.cardMetaFontSize,
            color: context.appColorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: .w700,
            fontSize: layout.cardStatValueFontSize,
            color: isHighlighted ? context.appColorScheme.primary : context.appColorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

class _OrderItemTile extends StatelessWidget {
  final OrdersViewLayout layout;
  final CrabOrder order;
  final CartItem item;
  final String image;
  final Function(String) onSupportSendMessagePressed;
  const _OrderItemTile({
    required this.layout,
    required this.order,
    required this.item,
    required this.image,
    required this.onSupportSendMessagePressed,
  });

  @override
  Widget build(BuildContext context) {
    final double pixelSize = MediaQuery.devicePixelRatioOf(context) * layout.cardThumbnailSize;
    return Row(
      crossAxisAlignment: .center,
      children: [
        Container(
          height: layout.cardThumbnailSize,
          width: layout.cardThumbnailSize,
          decoration: BoxDecoration(
            borderRadius: .circular(layout.dialogItemImageCornerRadius),
          ),
          clipBehavior: .antiAlias,
          child: CachedNetworkImage(
            imageUrl: ImageUrl.productTiny(image),
            fit: .cover,
            memCacheWidth: pixelSize.round(),
            memCacheHeight: pixelSize.round(),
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
        SizedBox(width: layout.dialogItemContentPadding.left),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            spacing: layout.dialogChipSpacing,
            children: [
              Text(
                item.productName,
                maxLines: 2,
                overflow: .ellipsis,
                style: TextStyle(
                  fontWeight: .w600,
                  fontSize: layout.bodyFontSize,
                  color: context.appColorScheme.onSurface,
                ),
              ),
              if (item.purchaseData.isNotEmpty)
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Wrap(
                      spacing: layout.dialogChipSpacing,
                      runSpacing: layout.dialogChipSpacing,
                      children: [
                        for (var entry in item.purchaseData.entries)
                          ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                            child: _MetadataChip(
                              layout: layout,
                              text: entry.value,
                            ),
                          ),
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
        SizedBox(width: layout.dialogItemContentPadding.left),
        Column(
          crossAxisAlignment: .end,
          mainAxisSize: .min,
          spacing: layout.dialogChipSpacing,
          children: [
            Text(
              '\$${item.checkoutPrice.toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: .w700,
                fontSize: layout.priceFontSize,
                color: context.appColorScheme.onSurface,
              ),
            ),
            _TextSupportButton(
              layout: layout,
              onPressed: () {
                onSupportSendMessagePressed(
                  'The user requested help on order: \n ${order.orderId} about ${item.id} (${item.productName})',
                );
                context.pop();
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _MetadataChip extends StatelessWidget {
  final OrdersViewLayout layout;
  final String text;
  const _MetadataChip({required this.layout, required this.text});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.appColorScheme.surfaceContainerHigh,
        borderRadius: .circular(layout.detailsChipCornerRadius),
      ),
      child: Padding(
        padding: layout.detailsChipPadding,
        child: Text(
          text,
          maxLines: 1,
          overflow: .ellipsis,
          style: TextStyle(
            fontSize: layout.detailsChipFontSize,
            color: context.appColorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _OutlinedSupportButton extends StatelessWidget {
  final OrdersViewLayout layout;
  final VoidCallback onPressed;
  const _OutlinedSupportButton({required this.layout, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final Color color = context.appColorScheme.onPrimaryContainer;
    return Material(
      color: context.appColorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: context.appColorScheme.outline.withValues(alpha: .5)),
        borderRadius: .circular(layout.dialogSupportCornerRadius),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: .circular(layout.dialogSupportCornerRadius),
        child: Padding(
          padding: layout.dialogSupportButtonPadding * 2,
          child: Row(
            mainAxisSize: .min,
            children: [
              Text(
                context.l10n.support.trim(),
                style: TextStyle(
                  fontWeight: .w500,
                  fontSize: layout.cardMetaFontSize,
                  color: color,
                ),
              ),
              SizedBox(width: layout.dialogChipSpacing),
              Icon(Icons.send_rounded, size: layout.cardIconSize * .8, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _TextSupportButton extends StatelessWidget {
  final OrdersViewLayout layout;
  final VoidCallback onPressed;
  const _TextSupportButton({required this.layout, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final Color color = context.appColorScheme.onPrimaryContainer;
    return InkWell(
      onTap: onPressed,
      borderRadius: .circular(layout.detailsChipCornerRadius),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: layout.dialogChipSpacing,
          vertical: layout.dialogChipSpacing,
        ),
        child: Row(
          mainAxisSize: .min,
          children: [
            Text(
              context.l10n.support.trim(),
              style: TextStyle(
                fontWeight: .w500,
                fontSize: layout.cardMetaFontSize,
                color: color,
              ),
            ),
            SizedBox(width: layout.dialogChipSpacing),
            Icon(Icons.send_rounded, size: layout.cardIconSize * .8, color: color),
          ],
        ),
      ),
    );
  }
}
