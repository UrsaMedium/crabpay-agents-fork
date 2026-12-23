import 'dart:async';
import 'dart:math' as math;

import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_event.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card/material_product_card.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card/web_material_product_card.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Layout values shared by the product card variants (regular, horizontal and
/// small). Card size and size-relative fonts still come from the caller's
/// width/height; this carries the paddings that must follow the app layout.
@immutable
class ProductCardLayout extends Equatable {
  /// Gap between the card edge and its image (regular card).
  final double imagePadding;

  /// Horizontal inset of the text lines.
  final double textHorizontalPadding;

  /// Horizontal inset of the compact price line (horizontal card).
  final double compactTextHorizontalPadding;

  /// Small vertical inset around text lines.
  final double textVerticalPaddingSmall;

  /// Medium vertical inset around text lines.
  final double textVerticalPaddingMedium;

  /// Horizontal inset of the title in the small card.
  final double smallTitleHorizontalPadding;

  const ProductCardLayout({
    required this.imagePadding,
    required this.textHorizontalPadding,
    required this.compactTextHorizontalPadding,
    required this.textVerticalPaddingSmall,
    required this.textVerticalPaddingMedium,
    required this.smallTitleHorizontalPadding,
  });

  factory ProductCardLayout.fromAppLayout(AppLayoutState layout) {
    final double padding = math.max(0.0, layout.standardPadding);

    return ProductCardLayout(
      imagePadding: padding / 2,
      textHorizontalPadding: padding * 1.25,
      compactTextHorizontalPadding: padding,
      textVerticalPaddingSmall: padding / 5,
      textVerticalPaddingMedium: padding / 3,
      smallTitleHorizontalPadding: padding / 4,
    );
  }

  @override
  List<Object?> get props => [
    imagePadding,
    textHorizontalPadding,
    compactTextHorizontalPadding,
    textVerticalPaddingSmall,
    textVerticalPaddingMedium,
    smallTitleHorizontalPadding,
  ];
}

@immutable
class ProductCardState extends Equatable {
  final ProductCardLayout layout;

  const ProductCardState({required this.layout});

  factory ProductCardState.fromLayout(AppLayoutState layout) =>
      ProductCardState(layout: ProductCardLayout.fromAppLayout(layout));

  ProductCardState copyWith({ProductCardLayout? layout}) => ProductCardState(layout: layout ?? this.layout);

  @override
  List<Object?> get props => [layout];
}

class ProductCardCubit extends Cubit<ProductCardState> {
  final AppLayoutCubit _appLayoutCubit;
  late final StreamSubscription _layoutSubscription;

  ProductCardCubit({required AppLayoutCubit layoutCubit})
    : _appLayoutCubit = layoutCubit,
      super(ProductCardState.fromLayout(layoutCubit.state)) {
    _layoutSubscription = _appLayoutCubit.stream.listen(
      (layoutState) => _syncLayout(layoutState),
    );
  }

  void _syncLayout(AppLayoutState layout) => emit(
    state.copyWith(layout: ProductCardLayout.fromAppLayout(layout)),
  );

  @override
  Future<void> close() {
    _layoutSubscription.cancel();
    return super.close();
  }
}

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
          if (kIsWeb) {
            return WebMaterialProductCard(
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
          }
          final materialAndroidView = MaterialProductCard(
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
          if (defaultTargetPlatform == TargetPlatform.iOS) {
            // TODO(platform-ui): iOS (Cupertino) UI
            return materialAndroidView;
          }
          // Material Android UI
          return materialAndroidView;
        },
      ),
    );
  }
}
