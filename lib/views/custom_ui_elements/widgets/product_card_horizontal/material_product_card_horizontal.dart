import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/utilities.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card/product_card_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/material_shimering_place_holder.dart';
import 'package:material_ui/material_ui.dart';

class MaterialProductCardHorizontal extends StatelessWidget {
  final String id;
  final String tag;
  final String imageUrl;
  final String productName;
  final String description;
  final String price;
  final double height;
  final double width;
  final double cornerRadius;
  final Color? cardTintColor;
  final ProductCardLayout layout;
  const MaterialProductCardHorizontal({
    super.key,
    required this.id,
    required this.tag,
    required this.imageUrl,
    required this.productName,
    required this.description,
    required this.price,
    required this.height,
    required this.width,
    this.cardTintColor,
    required this.cornerRadius,
    required this.layout,
  });

  static const _paddingCoef = .02;

  @override
  Widget build(BuildContext context) {
    final imagePadding = height * _paddingCoef;
    final imageSize = math.max(0.0, height - imagePadding * 2);
    final imageCornerRadius = math.max(0.0, cornerRadius - imagePadding);
    return Material(
      clipBehavior: .antiAlias,
      shape: RoundedRectangleBorder(borderRadius: .circular(cornerRadius)),
      color: context.appColorScheme.surfaceContainer,
      elevation: 5,
      surfaceTintColor: cardTintColor ?? context.appColorScheme.primary,
      child: SizedBox(
        height: height,
        width: width,
        child: InkWell(
          onTap: () => globalOpenProductCardCallBack(
            context: context,
            productId: id,
            tag: tag,
          ),
          // The card keeps a fixed height, so its text must not grow with the system text scale.
          child: MediaQuery.withNoTextScaling(
            child: Row(
              children: [
                Padding(
                  padding: .all(imagePadding),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Padding(
                        padding: .symmetric(
                          horizontal: layout.textHorizontalPadding,
                          vertical: height * .05,
                        ),
                        child: Text(
                          productName,
                          maxLines: 1,
                          overflow: .ellipsis,
                          style: TextStyle(
                            fontSize: height / 8,
                            fontWeight: .w700,
                            color: context.appColorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: layout.textHorizontalPadding),
                        child: Text(
                          description,
                          maxLines: 3,
                          overflow: .ellipsis,
                          style: TextStyle(
                            fontSize: height / 12,
                            fontWeight: .w400,
                            color: context.appColorScheme.onSurface.withValues(
                              alpha: .7,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: layout.compactTextHorizontalPadding,
                          vertical: layout.textVerticalPaddingMedium,
                        ),
                        child: Text(
                          price,
                          maxLines: 1,
                          overflow: .ellipsis,
                          style: TextStyle(
                            fontSize: height / 10,
                            fontWeight: .w900,
                            color: context.appColorScheme.onSurface,
                          ),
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
