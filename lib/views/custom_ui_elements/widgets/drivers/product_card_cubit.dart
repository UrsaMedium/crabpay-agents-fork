import 'dart:async';
import 'dart:math' as math;

import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:equatable/equatable.dart';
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
      textVerticalPaddingSmall: padding / 4,
      textVerticalPaddingMedium: padding / 2,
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
