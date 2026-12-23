import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/utilities.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card/product_card_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialProductCard extends StatelessWidget {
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
  const WebMaterialProductCard({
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
    final colorScheme = context.appColorScheme;
    final imageSize = math.max(0.0, width - layout.imagePadding * 2);
    final imageCornerRadius = math.max(0.0, cornerRadius - layout.imagePadding);
    return SizedBox(
      height: width * 1.6 + 2,
      width: width,
      child: Semantics(
        button: true,
        label: '$productName, $price',
        child: Card(
          margin: const EdgeInsets.all(0),
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cornerRadius)),
          color: colorScheme.surfaceContainer,
          elevation: 5,
          surfaceTintColor: cardTintColor ?? colorScheme.primary,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: InkWell(
              onTap: () => globalOpenProductCardCallBack(
                context: context,
                productId: id,
                tag: tag,
              ),
              borderRadius: BorderRadius.circular(cornerRadius),
              mouseCursor: SystemMouseCursors.click,
              hoverColor: colorScheme.onSurface.withValues(alpha: .04),
              focusColor: colorScheme.primary.withValues(alpha: .08),
              // The card keeps a fixed aspect ratio, so its text must not grow with the system text scale.
              child: MediaQuery.withNoTextScaling(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.all(layout.imagePadding),
                      child: Hero(
                        tag: tag,
                        createRectTween: (begin, end) => MaterialRectArcTween(begin: begin, end: end),
                        child: Material(
                          borderRadius: BorderRadius.circular(imageCornerRadius),
                          clipBehavior: Clip.antiAlias,
                          child: CachedNetworkImage(
                            imageUrl: ImageUrl.productSmall(imageUrl),
                            width: imageSize,
                            height: imageSize,
                            fit: BoxFit.cover,
                            errorWidget: (context, error, stackTrace) => Container(
                              color: colorScheme.onInverseSurface,
                              alignment: Alignment.center,
                              child: Text(context.l10n.emptyKey),
                            ),
                            placeholder: (context, url) => ShimeringPlaceHolderDriver(
                              width: imageSize,
                              height: imageSize,
                              cornerRadius: imageCornerRadius,
                              color: colorScheme.surfaceContainerHigh,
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
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: width / 8,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: layout.textHorizontalPadding),
                      child: SizedBox(
                        // Always reserve exactly two lines: (width / 12) * 1.2 * 2.
                        height: width / 5,
                        child: Text(
                          description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: width / 12,
                            height: 1.2,
                            fontWeight: FontWeight.w400,
                            color: colorScheme.onSurface.withValues(alpha: .7),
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
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: width / 10,
                          fontWeight: FontWeight.w900,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
