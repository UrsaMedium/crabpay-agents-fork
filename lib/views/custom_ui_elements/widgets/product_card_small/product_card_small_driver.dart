import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_event.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card/product_card_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card_small/material_product_card_small.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card_small/web_material_product_card_small.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
          final finalTag = '${widget.product.id}-${widget.tag}';
          if (kIsWeb) {
            return WebMaterialProductCardSmall(
              id: widget.product.id,
              imageUrl: widget.product.imageUrl,
              productName: widget.product.name,
              description: isEn ? widget.product.descriptionEng : widget.product.descriptionRu,
              tag: finalTag,
              width: widget.width,
              margin: widget.margin,
              cornerRadius: widget.cornerRadius ?? widget.width * .1,
              cardTintColor: cardTintColor == null ? null : Color(cardTintColor),
              padding: widget.padding,
              layout: layout,
            );
          }
          final materialAndroidView = MaterialProductCardSmall(
            id: widget.product.id,
            imageUrl: widget.product.imageUrl,
            productName: widget.product.name,
            description: isEn ? widget.product.descriptionEng : widget.product.descriptionRu,
            tag: finalTag,
            width: widget.width,
            margin: widget.margin,
            cornerRadius: widget.cornerRadius ?? widget.width * .1,
            cardTintColor: cardTintColor == null ? null : Color(cardTintColor),
            padding: widget.padding,
            layout: layout,
          );
          if (defaultTargetPlatform == TargetPlatform.iOS) {
            // TODO(platform-ui): iOS (Cupertino) UI
            return materialAndroidView;
          }
          return materialAndroidView;
        },
      ),
    );
  }
}
