import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_event.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card/product_card_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card_horizontal/material_product_card_horizontal.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card_horizontal/web_material_product_card_horizontal.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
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
          if (kIsWeb) {
            return WebMaterialProductCardHorizontal(
              id: widget.product.id,
              imageUrl: widget.product.imageUrl,
              productName: widget.product.name,
              description: isEn ? widget.product.shortDescriptionEng : widget.product.shortDescriptionRu,
              price: formatRubPrice(widget.product.adPrice),
              tag: widget.tag,
              height: widget.height,
              width: widget.width,
              cornerRadius: widget.cornerRadius ?? widget.height * .1,
              cardTintColor: cardTintColor == null ? null : Color(cardTintColor),
              layout: layout,
            );
          }
          final materialAndroidView = MaterialProductCardHorizontal(
            id: widget.product.id,
            imageUrl: widget.product.imageUrl,
            productName: widget.product.name,
            description: isEn ? widget.product.shortDescriptionEng : widget.product.shortDescriptionRu,
            price: formatRubPrice(widget.product.adPrice),
            tag: widget.tag,
            height: widget.height,
            width: widget.width,
            cornerRadius: widget.cornerRadius ?? widget.height * .1,
            cardTintColor: cardTintColor == null ? null : Color(cardTintColor),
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
