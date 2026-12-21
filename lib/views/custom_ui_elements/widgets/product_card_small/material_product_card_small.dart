import 'dart:math' as math;

import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card/product_card_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/material_shimering_place_holder.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/utilities.dart';
import 'package:material_ui/material_ui.dart';

class MaterialProductCardSmall extends StatelessWidget {
  final String id;
  final String tag;
  final String imageUrl;
  final String productName;
  final String description;
  final double width;
  final double padding;
  final double? margin;
  final double cornerRadius;
  final Color? cardTintColor;
  final ProductCardLayout layout;
  const MaterialProductCardSmall({
    super.key,
    required this.imageUrl,
    required this.productName,
    required this.description,
    required this.tag,
    required this.width,
    required this.cornerRadius,
    this.cardTintColor,
    required this.id,
    required this.padding,
    this.margin,
    required this.layout,
  });

  @override
  Widget build(BuildContext context) {
    final imageSize = math.max(0.0, width - padding * 2);
    final imageCornerRadius = math.max(0.0, cornerRadius - padding);
    return Padding(
      padding: .all(margin ?? 0),
      child: SizedBox(
        height: width * 1.25,
        width: width,
        child: Material(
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
                children: [
                  Padding(
                    padding: .all(padding),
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
                            alignment: .center,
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
                    child: Center(
                      child: Padding(
                        padding: .symmetric(horizontal: layout.smallTitleHorizontalPadding),
                        child: Text(
                          productName,
                          maxLines: 1,
                          overflow: .ellipsis,
                          style: TextStyle(
                            fontSize: width / 8,
                            fontWeight: .w700,
                            color: context.appColorScheme.onPrimaryContainer,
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
    );
  }
}
