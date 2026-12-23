import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/cart_item_model.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/cart_item_widget/cart_item_widget_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialCartItemWidget extends StatelessWidget {
  final Function(CartItem) onACartItemDelete;
  final Product product;
  final CartItem cartItem;
  final bool isBeingDeleted;
  final bool isExpanded;
  final VoidCallback setExpanded;
  final String details;
  final Color? surfaceTintColor;
  final CartItemWidgetLayout layout;

  const WebMaterialCartItemWidget({
    super.key,
    required this.onACartItemDelete,
    required this.product,
    required this.cartItem,
    required this.isBeingDeleted,
    required this.isExpanded,
    required this.setExpanded,
    required this.details,
    this.surfaceTintColor,
    required this.layout,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.appColorScheme;
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);
    final double deleteHitSize = math.max(48, layout.deleteButtonSize);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: layout.horizontalPadding),
      child: Card(
        elevation: 3,
        surfaceTintColor: surfaceTintColor,
        clipBehavior: Clip.antiAlias,
        color: colors.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(layout.cornerRadius),
          side: BorderSide(color: colors.surfaceContainerHigh),
        ),
        child: Stack(
          children: [
            MouseRegion(
              cursor: isBeingDeleted ? SystemMouseCursors.basic : SystemMouseCursors.click,
              child: InkWell(
                onTap: isBeingDeleted ? null : setExpanded,
                hoverColor: colors.onSurface.withValues(alpha: 0.04),
                focusColor: colors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(layout.cornerRadius),
                child: Padding(
                  padding: EdgeInsets.all(layout.innerPadding),
                  child: AnimatedSize(
                    duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 200),
                    alignment: Alignment.topCenter,
                    curve: Curves.easeInOutCubic,
                    child: Row(
                      crossAxisAlignment: isExpanded ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                      children: [
                        Container(
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(layout.imageCornerRadius),
                          ),
                          child: CachedNetworkImage(
                            imageUrl: ImageUrl.productSmall(product.imageUrl),
                            fit: BoxFit.cover,
                            height: layout.imageSize,
                            width: layout.imageSize,
                            errorWidget: (context, error, stackTrace) => Container(
                              color: colors.onInverseSurface,
                              alignment: Alignment.center,
                              child: Text(context.l10n.emptyKey),
                            ),
                            placeholder: (context, url) => ShimeringPlaceHolderDriver(
                              width: layout.imageSize,
                              height: layout.imageSize,
                              cornerRadius: layout.imageCornerRadius,
                              color: colors.surfaceContainerHigh,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: layout.textPadding,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name,
                                  style: TextStyle(fontSize: layout.titleFontSize),
                                ),
                                Text(
                                  '${cartItem.checkoutPrice}',
                                  style: TextStyle(
                                    fontSize: layout.priceFontSize,
                                    color: colors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (isExpanded)
                                  Text(
                                    details,
                                    style: TextStyle(fontSize: layout.titleFontSize),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(
                            right: layout.deleteButtonRightMargin,
                            top: isExpanded ? layout.deleteButtonExpandedTopMargin : 0,
                          ),
                          child: SizedBox(
                            width: deleteHitSize,
                            height: deleteHitSize,
                            child: Center(
                              child: Container(
                                height: layout.deleteButtonSize,
                                width: layout.deleteButtonSize,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  color: colors.onPrimary,
                                  borderRadius: BorderRadius.circular(layout.deleteButtonSize),
                                ),
                                child: IconButton(
                                  tooltip: context.l10n.delete,
                                  iconSize: layout.deleteIconSize,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  style: IconButton.styleFrom(
                                    hoverColor: colors.onSurface.withValues(alpha: 0.08),
                                    focusColor: colors.primary.withValues(alpha: 0.12),
                                  ),
                                  onPressed: isBeingDeleted ? null : () => onACartItemDelete(cartItem),
                                  icon: const Icon(Icons.delete_outline_rounded),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (isBeingDeleted)
              Positioned.fill(
                child: FrostedContainer(
                  // Static scrim: never read back the scrolling list mid-frame.
                  highGraphics: false,
                  borderRadius: BorderRadius.circular(layout.cornerRadius),
                  color: colors.surfaceContainer,
                  border: const FrostedBorderStyle.none(),
                  child: AbsorbPointer(
                    absorbing: true,
                    child: Center(
                      child: Semantics(
                        liveRegion: true,
                        label: context.l10n.deleting,
                        child: Text(
                          context.l10n.deleting,
                          style: TextStyle(fontSize: layout.deletingFontSize),
                        ),
                      ),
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
