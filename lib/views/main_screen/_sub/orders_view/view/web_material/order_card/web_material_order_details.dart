import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/cart_item_model.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/crab_order_model.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showWebMaterialOrdersOrderDetailsDialog({
  required BuildContext context,
  required CrabOrder order,
  required OrdersViewLayout layout,
  required Function(String) onSupportSendMessagePressed,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => WebMaterialOrderDetails(
      layout: layout,
      order: order,
      onSupportSendMessagePressed: onSupportSendMessagePressed,
    ),
  );
}

class WebMaterialOrderDetails extends StatelessWidget {
  final OrdersViewLayout layout;
  final Function(String) onSupportSendMessagePressed;
  final CrabOrder order;

  const WebMaterialOrderDetails({
    super.key,
    required this.layout,
    required this.order,
    required this.onSupportSendMessagePressed,
  });

  @override
  Widget build(BuildContext context) {
    final List<String> itemImages = order.items.map((item) => order.itemsToImagesMap[item] ?? 'error').toList();
    final maxDialogHeight = math.min(
      layout.dialogMaxHeight,
      MediaQuery.sizeOf(context).height * .85,
    );

    return Dialog(
      insetPadding: layout.dialogInsetPadding,
      backgroundColor: context.appColorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: context.appColorScheme.outline.withValues(alpha: .1),
          width: layout.dialogBorderWidth,
        ),
        borderRadius: BorderRadius.circular(layout.dialogCornerRadius),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: layout.dialogWidth,
          maxHeight: maxDialogHeight,
        ),
        padding: layout.dialogContentPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: layout.dialogSectionSpacing,
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  borderRadius: BorderRadius.circular(layout.dialogInnerCornerRadius),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: layout.dialogListPadding,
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
    final colorScheme = context.appColorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: layout.dialogSectionSpacing,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${context.l10n.order}: ${order.orderIdToDisplay}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: layout.cardTitleFontSize,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    order.orderDate,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: layout.cardMetaFontSize,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: layout.dialogSectionSpacing),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              tooltip: context.l10n.close,
              constraints: BoxConstraints(
                minWidth: layout.minTapTargetSize,
                minHeight: layout.minTapTargetSize,
              ),
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerRight,
          child: _OutlinedSupportButton(
            layout: layout,
            onPressed: () {
              onSupportSendMessagePressed(
                'The user requested help on order: \n ${order.orderId}',
              );
              Navigator.of(context).pop();
            },
          ),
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
    final colorScheme = context.appColorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: layout.cardMetaFontSize,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: layout.cardStatValueFontSize,
            color: isHighlighted ? colorScheme.primary : colorScheme.onSurface,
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
    final colorScheme = context.appColorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          height: layout.cardThumbnailSize,
          width: layout.cardThumbnailSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(layout.dialogItemImageCornerRadius),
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
                  fontSize: layout.detailsChipFontSize,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            placeholder: (context, url) => ShimeringPlaceHolderDriver(
              width: layout.cardThumbnailSize,
              height: layout.cardThumbnailSize,
              cornerRadius: layout.dialogItemImageCornerRadius,
              color: colorScheme.surfaceContainerHigh,
            ),
          ),
        ),
        SizedBox(width: layout.dialogItemContentPadding.left),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: layout.dialogChipSpacing,
            children: [
              Text(
                item.productName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: layout.bodyFontSize,
                  color: colorScheme.onSurface,
                ),
              ),
              if (item.purchaseData.isNotEmpty)
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Wrap(
                      spacing: layout.dialogChipSpacing,
                      runSpacing: layout.dialogChipSpacing,
                      children: [
                        for (final entry in item.purchaseData.entries)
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
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          spacing: layout.dialogChipSpacing,
          children: [
            Text(
              '\$${item.checkoutPrice.toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: layout.priceFontSize,
                color: colorScheme.onSurface,
              ),
            ),
            _TextSupportButton(
              layout: layout,
              itemLabel: item.productName,
              onPressed: () {
                onSupportSendMessagePressed(
                  'The user requested help on order: \n ${order.orderId} about ${item.id} (${item.productName})',
                );
                Navigator.of(context).pop();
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
    final colorScheme = context.appColorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(layout.detailsChipCornerRadius),
      ),
      child: Padding(
        padding: layout.detailsChipPadding,
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: layout.detailsChipFontSize,
            color: colorScheme.onSurfaceVariant,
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
    final colorScheme = context.appColorScheme;
    final color = colorScheme.onPrimaryContainer;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: layout.minTapTargetSize,
        minHeight: layout.minTapTargetSize,
      ),
      child: Material(
        color: colorScheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colorScheme.outline.withValues(alpha: .5)),
          borderRadius: BorderRadius.circular(layout.dialogSupportCornerRadius),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(layout.dialogSupportCornerRadius),
          hoverColor: colorScheme.onSurface.withValues(alpha: .06),
          focusColor: colorScheme.primary.withValues(alpha: .1),
          child: Padding(
            padding: layout.dialogSupportButtonPadding * 2,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  context.l10n.support.trim(),
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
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
      ),
    );
  }
}

class _TextSupportButton extends StatelessWidget {
  final OrdersViewLayout layout;
  final String itemLabel;
  final VoidCallback onPressed;

  const _TextSupportButton({
    required this.layout,
    required this.itemLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final color = colorScheme.onPrimaryContainer;

    return Semantics(
      button: true,
      label: '${context.l10n.support.trim()} $itemLabel',
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: layout.minTapTargetSize,
          minHeight: layout.minTapTargetSize,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(layout.detailsChipCornerRadius),
            hoverColor: colorScheme.onSurface.withValues(alpha: .06),
            focusColor: colorScheme.primary.withValues(alpha: .1),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: layout.dialogChipSpacing,
                vertical: layout.dialogChipSpacing,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    context.l10n.support.trim(),
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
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
        ),
      ),
    );
  }
}
