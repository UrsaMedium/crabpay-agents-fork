import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/utilities.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/material_shimering_place_holder.dart';
import 'package:material_ui/material_ui.dart';

class ProductCardImageOnly extends StatelessWidget {
  final Product product;
  final String tag;
  final double width;
  final double height;
  final double? cornerRadius;
  final double margin;
  const ProductCardImageOnly({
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
    final radius = cornerRadius ?? (width > height ? height * .1 : width * .1);
    final prefix = '${product.id}-';
    final heroTag = tag.startsWith(prefix) ? tag : '$prefix$tag';
    return Padding(
      padding: .symmetric(horizontal: margin),
      child: SizedBox(
        height: height,
        width: width,
        child: Semantics(
          button: true,
          label: product.name,
          child: Material(
            color: context.appColorScheme.surfaceContainer,
            borderRadius: .circular(radius),
            clipBehavior: .antiAlias,
            child: InkWell(
              borderRadius: BorderRadius.circular(radius),
              mouseCursor: SystemMouseCursors.click,
              onTap: () => globalOpenProductCardCallBack(
                context: context,
                productId: product.id,
                tag: heroTag,
              ),
              child: Hero(
                tag: heroTag,
                createRectTween: (begin, end) => MaterialRectArcTween(begin: begin, end: end),
                child: CachedNetworkImage(
                  imageUrl: ImageUrl.productSmall(product.imageUrl),
                  fit: .cover,
                  errorWidget: (context, error, stackTrace) => Container(
                    color: context.appColorScheme.onInverseSurface,
                    alignment: Alignment.center,
                    child: Text(context.l10n.emptyKey),
                  ),
                  placeholder: (context, url) => MaterialShimeringPlaceHolder(
                    width: width,
                    height: height,
                    cornerRadius: radius,
                    color: context.appColorScheme.surfaceContainerHigh,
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
