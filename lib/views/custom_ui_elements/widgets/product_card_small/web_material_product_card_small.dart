import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/utilities.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card/product_card_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialProductCardSmall extends StatelessWidget {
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
  const WebMaterialProductCardSmall({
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
    final colorScheme = context.appColorScheme;
    final imageSize = math.max(0.0, width - padding * 2);
    final imageCornerRadius = math.max(0.0, cornerRadius - padding);
    return Padding(
      padding: EdgeInsets.all(margin ?? 0),
      child: SizedBox(
        height: width * 1.25,
        width: width,
        child: Semantics(
          button: true,
          label: productName,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Material(
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cornerRadius)),
              color: colorScheme.surfaceContainer,
              elevation: 5,
              surfaceTintColor: cardTintColor ?? colorScheme.primary,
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
                    children: [
                      Padding(
                        padding: EdgeInsets.all(padding),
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
                      Expanded(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: layout.smallTitleHorizontalPadding),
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
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
