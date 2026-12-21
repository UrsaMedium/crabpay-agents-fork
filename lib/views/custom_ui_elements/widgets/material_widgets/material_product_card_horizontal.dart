import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_event.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/utilities.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/drivers/product_card_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/material_shimering_place_holder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductCardHorizontalDriver extends StatefulWidget {
  final Product product; //also tag identoty
  final String tag;
  final double height;
  final double width;
  final double? cornerRadius;
  const ProductCardHorizontalDriver({
    super.key,
    required this.product,
    required this.tag,
    required this.height,
    required this.width,
    this.cornerRadius,
  });

  @override
  State<ProductCardHorizontalDriver> createState() => _ProductCardHorizontalDriverState();
}

class _ProductCardHorizontalDriverState extends State<ProductCardHorizontalDriver> {
  late final ProductCardCubit _productCardCubit;

  void _requestTintIfNeeded() {
    final cached = context.read<DatabaseBloc>().state.cachedProductImageDominantColor?[widget.product.id];
    if (cached == null) {
      context.read<DatabaseBloc>().add(
        DatabaseEventGetProductCardTintColor(product: widget.product),
      );
    }
  }

  @override
  void initState() {
    _productCardCubit = ProductCardCubit(
      layoutCubit: context.read<AppLayoutCubit>(),
    );
    _requestTintIfNeeded();
    super.initState();
  }

  @override
  void didUpdateWidget(covariant ProductCardHorizontalDriver oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.id != widget.product.id) {
      _requestTintIfNeeded();
    }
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
          final prefix = '${widget.product.id}-';
          final finalTag = widget.tag.startsWith(prefix) ? widget.tag : '$prefix${widget.tag}';
          return _MaterialProductCardHorizontal(
            id: widget.product.id,
            imageUrl: widget.product.imageUrl,
            productName: widget.product.name,
            description: isEn ? widget.product.shortDescriptionEng : widget.product.shortDescriptionRu,
            price: formatRubPrice(widget.product.adPrice),
            tag: finalTag,
            height: widget.height,
            width: widget.width,
            cornerRadius: widget.cornerRadius ?? widget.height * .1,
            cardTintColor: cardTintColor == null ? null : Color(cardTintColor),
            layout: layout,
          );
        },
      ),
    );
  }
}

class _MaterialProductCardHorizontal extends StatelessWidget {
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
  const _MaterialProductCardHorizontal({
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

  @override
  Widget build(BuildContext context) {
    final imagePadding = layout.imagePadding;
    final imageSize = math.max(0.0, height - imagePadding * 2);
    final imageCornerRadius = math.max(0.0, cornerRadius - imagePadding);
    final titleFont = math.max(13.0, height / 8);
    final descriptionFont = math.max(12.0, height / 12);
    final priceFont = math.max(13.0, height / 10);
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
                            maxLines: 3,
                            overflow: .ellipsis,
                            style: TextStyle(
                              fontSize: descriptionFont,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
