import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/utilities.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialProductCardImageOnly extends StatelessWidget {
  final Product product;
  final String tag;
  final double width;
  final double height;
  final double? cornerRadius;
  final double margin;
  const WebMaterialProductCardImageOnly({
    super.key,
    required this.product,
    required this.tag,
    required this.width,
    required this.height,
    this.cornerRadius,
    required this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final radius = cornerRadius ?? (width > height ? height * .1 : width * .1);
    final heroTag = '${product.id}-$tag';
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: margin),
      child: SizedBox(
        width: width,
        height: height,
        child: Semantics(
          button: true,
          label: product.name,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Material(
              type: MaterialType.transparency,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: heroTag,
                    createRectTween: (begin, end) => MaterialRectArcTween(begin: begin, end: end),
                    child: CachedNetworkImage(
                      imageUrl: ImageUrl.productSmall(product.imageUrl),
                      width: width,
                      height: height,
                      fit: BoxFit.cover,
                      errorWidget: (context, error, stackTrace) => Container(
                        color: colorScheme.onInverseSurface,
                        alignment: Alignment.center,
                        child: Text(context.l10n.emptyKey),
                      ),
                      placeholder: (context, url) => ShimeringPlaceHolderDriver(
                        width: width,
                        height: height,
                        cornerRadius: radius,
                        color: colorScheme.surfaceContainerHigh,
                      ),
                    ),
                  ),
                  Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: () => globalOpenProductCardCallBack(
                        context: context,
                        productId: product.id,
                        tag: heroTag,
                      ),
                      borderRadius: BorderRadius.circular(radius),
                      mouseCursor: SystemMouseCursors.click,
                      hoverColor: colorScheme.onSurface.withValues(alpha: .06),
                      focusColor: colorScheme.primary.withValues(alpha: .12),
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
