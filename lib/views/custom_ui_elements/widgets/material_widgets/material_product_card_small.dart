import 'dart:math' as math;

import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_event.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/drivers/product_card_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/material_shimering_place_holder.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crabpay/core/utilities.dart';
import 'package:material_ui/material_ui.dart';

class ProductCardSmallDriver extends StatefulWidget {
  final Product product; //also tag identoty
  final String tag;
  final double width;
  final double? cornerRadius;
  final double padding;
  final double? margin;
  const ProductCardSmallDriver({
    super.key,
    required this.product,
    required this.tag,
    required this.width,
    this.cornerRadius,
    required this.padding,
    this.margin,
  });

  @override
  State<ProductCardSmallDriver> createState() => _ProductCardSmallDriverState();
}

class _ProductCardSmallDriverState extends State<ProductCardSmallDriver> {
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
  void didUpdateWidget(covariant ProductCardSmallDriver oldWidget) {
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
          return _MaterialProductCardSmall(
            id: widget.product.id,
            imageUrl: widget.product.imageUrl,
            productName: widget.product.name,
            description: isEn ? widget.product.shortDescriptionEng : widget.product.shortDescriptionRu,
            tag: finalTag,
            width: widget.width,
            margin: widget.margin,
            cornerRadius: widget.cornerRadius ?? widget.width * .1,
            cardTintColor: cardTintColor == null ? null : Color(cardTintColor),
            padding: widget.padding,
            layout: layout,
          );
        },
      ),
    );
  }
}

class _MaterialProductCardSmall extends StatelessWidget {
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
  const _MaterialProductCardSmall({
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
                            fontSize: math.max(11.0, width / 8),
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
