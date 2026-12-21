import 'dart:math' as math;

import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/drivers/product_card_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/material_shimering_place_holder.dart';
import 'package:crabpay/core/utilities.dart';
import 'package:material_ui/material_ui.dart';

class MaterialProductCard extends StatelessWidget {
  final String id;
  final String tag;
  final String imageUrl;
  final String productName;
  final String description;
  final String price;
  final double width;
  final double cornerRadius;
  final Color? cardTintColor;
  final ProductCardLayout layout;
  const MaterialProductCard({
    super.key,
    required this.imageUrl,
    required this.productName,
    required this.description,
    required this.price,
    required this.tag,
    required this.width,
    required this.cornerRadius,
    this.cardTintColor,
    required this.id,
    required this.layout,
  });

  @override
  Widget build(BuildContext context) {
    final imageSize = math.max(0.0, width - layout.imagePadding * 2);
    final imageCornerRadius = math.max(0.0, cornerRadius - layout.imagePadding);
    final titleFont = math.max(13.0, width / 8);
    final descriptionFont = math.max(12.0, width / 12);
    final priceFont = math.max(13.0, width / 10);
    return SizedBox(
      height: width * 1.6 + 2,
      width: width,
      child: Card(
        margin: EdgeInsets.all(0),
        clipBehavior: .antiAlias,
        shape: RoundedRectangleBorder(borderRadius: .circular(cornerRadius)),
        color: context.appColorScheme.surfaceContainer,
        elevation: 5,
        surfaceTintColor: cardTintColor ?? context.appColorScheme.primary,
        child: InkWell(
          onTap: () => globalOpenProductCardCallBack(
            context: context,
            productId: id,
            tag: tag,
          ),
          // The card keeps a fixed aspect ratio, so its text must not grow with the system text scale.
          child: MediaQuery.withNoTextScaling(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Padding(
                  padding: EdgeInsets.all(layout.imagePadding),
                  child: Hero(
                    tag: tag,
                    createRectTween: (begin, end) => MaterialRectArcTween(begin: begin, end: end),
                    child: Material(
                      borderRadius: .circular(imageCornerRadius),
                      clipBehavior: .antiAlias,
                      child: CachedNetworkImage(
                        imageUrl: ImageUrl.productSmall(imageUrl),
                        width: imageSize,
                        height: imageSize,
                        fit: .cover,
                        errorWidget: (context, error, stackTrace) => Container(
                          color: context.appColorScheme.onInverseSurface,
                          alignment: Alignment.center,
                          child: Text(context.l10n.emptyKey),
                        ),
                        placeholder: (context, url) => MaterialShimeringPlaceHolder(
                          width: imageSize,
                          height: imageSize,
                          cornerRadius: imageCornerRadius,
                          color: context.appColorScheme.surfaceContainerHigh,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: layout.textHorizontalPadding,
                    vertical: layout.textVerticalPaddingSmall,
                  ),
                  child: Text(
                    productName,
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: TextStyle(
                      fontSize: titleFont,
                      fontWeight: .w700,
                      color: context.appColorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: layout.textHorizontalPadding),
                    child: Text(
                      description,
                      maxLines: 2,
                      overflow: .ellipsis,
                      style: TextStyle(
                        fontSize: descriptionFont,
                        height: 1.2,
                        fontWeight: .w400,
                        color: context.appColorScheme.onSurface.withValues(
                          alpha: .7,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: layout.textHorizontalPadding,
                    vertical: layout.textVerticalPaddingMedium,
                  ),
                  child: Text(
                    price,
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: TextStyle(
                      fontSize: priceFont,
                      fontWeight: .w900,
                      color: context.appColorScheme.onSurface,
                    ),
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
