import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/cart_item_model.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/cart_item_widget/cart_item_widget_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/material_shimering_place_holder.dart';
import 'package:material_ui/material_ui.dart';

class MaterialCartItemWidget extends StatelessWidget {
  final Function(CartItem) onACartItemDelete;
  final Product product;
  final CartItem cartItem;
  final bool isBeingDeleted;
  final bool isExpanded;
  final VoidCallback setExpanded;
  final String details;
  final Color? surfaceTintColor;
  final CartItemWidgetLayout layout;
  const MaterialCartItemWidget({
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
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: layout.horizontalPadding),
      child: Card(
        elevation: 3,
        surfaceTintColor: surfaceTintColor,
        clipBehavior: Clip.antiAlias,
        color: context.appColorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(layout.cornerRadius),
          side: BorderSide(
            color: context.appColorScheme.surfaceContainerHigh,
          ),
        ),
        child: Stack(
          children: [
            InkWell(
              onTap: setExpanded,
              child: Padding(
                padding: EdgeInsets.all(layout.innerPadding),
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  alignment: Alignment.topCenter,
                  curve: Curves.easeInOutCubic,
                  child: Row(
                    crossAxisAlignment: isExpanded ? .start : .center,
                    children: [
                      Container(
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(layout.imageCornerRadius),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: ImageUrl.productSmall(product.imageUrl),
                          fit: .cover,
                          height: layout.imageSize,
                          width: layout.imageSize,
                          errorWidget: (context, error, stackTrace) => Container(
                            color: context.appColorScheme.onInverseSurface,
                            alignment: Alignment.center,
                            child: Text(context.l10n.emptyKey),
                          ),
                          placeholder: (context, url) => MaterialShimeringPlaceHolder(
                            width: layout.imageSize,
                            height: layout.imageSize,
                            cornerRadius: layout.imageCornerRadius,
                            color: context.appColorScheme.surfaceContainerHigh,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: layout.textPadding,
                          child: Column(
                            crossAxisAlignment: .start,
                            children: [
                              Text(
                                product.name,
                                style: TextStyle(fontSize: layout.titleFontSize),
                              ),
                              Text(
                                '${cartItem.checkoutPrice}',
                                style: TextStyle(
                                  fontSize: layout.priceFontSize,
                                  color: context.appColorScheme.primary,
                                  fontWeight: .w600,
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
                        margin: .only(
                          right: layout.deleteButtonRightMargin,
                          top: isExpanded ? layout.deleteButtonExpandedTopMargin : 0,
                        ),
                        height: layout.deleteButtonSize,
                        width: layout.deleteButtonSize,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: context.appColorScheme.onPrimary,
                          borderRadius: BorderRadius.circular(layout.deleteButtonSize),
                        ),
                        child: IconButton(
                          iconSize: layout.deleteIconSize,
                          padding: .all(0),
                          onPressed: () => onACartItemDelete(cartItem),
                          icon: Icon(Icons.delete_outline_rounded),
                        ),
                      ),
                    ],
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
                  color: context.appColorScheme.surfaceContainer,
                  border: const FrostedBorderStyle.none(),
                  child: AbsorbPointer(
                    absorbing: true,
                    child: Center(
                      child: Text(
                        context.l10n.deleting,
                        style: TextStyle(fontSize: layout.deletingFontSize),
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
