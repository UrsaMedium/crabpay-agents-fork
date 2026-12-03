import 'dart:math' as math;

import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_event.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/drivers/product_card_cubit.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/material_shimering_place_holder.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crabpay/core/utilities.dart';
import 'package:material_ui/material_ui.dart';

class ProductCardDriver extends StatefulWidget {
  final Product product; //also tag identoty
  final String tag;
  final double width;
  final double? cornerRadius;
  const ProductCardDriver({
    super.key,
    required this.product,
    required this.tag,
    required this.width,
    this.cornerRadius,
  });

  @override
  State<ProductCardDriver> createState() => _ProductCardDriverState();
}

class _ProductCardDriverState extends State<ProductCardDriver> {
  late final ProductCardCubit _productCardCubit;

  @override
  void initState() {
    _productCardCubit = ProductCardCubit(
      layoutCubit: context.read<AppLayoutCubit>(),
    );
    super.initState();
  }

  @override
  void dispose() {
    _productCardCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _productCardCubit,
      child: Builder(
        builder: (context) {
          final layout = context.select<ProductCardCubit, ProductCardLayout>(
            (cubit) => cubit.state.layout,
          );
          final cardTintColor = context.select<DatabaseBloc, int?>(
            (cubit) => cubit.state.cachedProductImageDominantColor?[widget.product.id],
          );
          final isEn = context.select<GlobalLanguageCubit, bool>(
            (cubit) => cubit.state.isEn,
          );
          if (cardTintColor == null) {
            context.read<DatabaseBloc>().add(
              DatabaseEventGetProductCardTintColor(product: widget.product),
            );
          }
          return _MaterialProductCard(
            id: widget.product.id,
            imageUrl: widget.product.imageUrl,
            productName: widget.product.name,
            description: isEn ? widget.product.shortDescriptionEng : widget.product.shortDescriptionRu,
            price: formatRubPrice(widget.product.adPrice),
            tag: widget.tag,
            width: widget.width,
            cornerRadius: widget.cornerRadius ?? widget.width * .1,
            cardTintColor: cardTintColor == null ? null : Color(cardTintColor),
            layout: layout,
          );
        },
      ),
    );
  }
}

class _MaterialProductCard extends StatelessWidget {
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
  const _MaterialProductCard({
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
    return SizedBox(
      height: width * 1.5 + 2,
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
                      fontSize: width / 8,
                      fontWeight: .w700,
                      color: context.appColorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: layout.textHorizontalPadding),
                  child: Text(
                    description,
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: TextStyle(
                      fontSize: width / 12,
                      fontWeight: .w400,
                      color: context.appColorScheme.onSurface.withValues(
                        alpha: .7,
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
                      fontSize: width / 10,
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
