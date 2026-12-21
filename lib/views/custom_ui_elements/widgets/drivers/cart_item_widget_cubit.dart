import 'dart:async';
import 'dart:math' as math;

import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Every layout value the cart item card needs, derived once per layout sync.
@immutable
class CartItemWidgetLayout extends Equatable {
  /// Gap between the card and the screen edges.
  final double horizontalPadding;

  /// Corner radius of the card.
  final double cornerRadius;

  /// Padding between the card border and its content.
  final double innerPadding;

  /// Width and height of the product thumbnail.
  final double imageSize;

  /// Corner radius of the thumbnail, concentric with [cornerRadius].
  final double imageCornerRadius;

  /// Padding around the title/price/details column.
  final EdgeInsets textPadding;

  /// Font size of the product name and the expanded purchase details.
  final double titleFontSize;

  /// Font size of the checkout price.
  final double priceFontSize;

  /// Font size of the "deleting" overlay label.
  final double deletingFontSize;

  /// Width and height of the delete button; never below a 48x48 tap target.
  final double deleteButtonSize;

  /// Size of the icon inside the delete button.
  final double deleteIconSize;

  /// Gap between the delete button and the card's right edge.
  final double deleteButtonRightMargin;

  /// Extra top margin of the delete button while the card is expanded.
  final double deleteButtonExpandedTopMargin;

  /// Blur strength of the overlay shown while the item is being deleted.
  final double deletingBlurSigma;

  const CartItemWidgetLayout({
    required this.horizontalPadding,
    required this.cornerRadius,
    required this.innerPadding,
    required this.imageSize,
    required this.imageCornerRadius,
    required this.textPadding,
    required this.titleFontSize,
    required this.priceFontSize,
    required this.deletingFontSize,
    required this.deleteButtonSize,
    required this.deleteIconSize,
    required this.deleteButtonRightMargin,
    required this.deleteButtonExpandedTopMargin,
    required this.deletingBlurSigma,
  });

  factory CartItemWidgetLayout.fromAppLayout(AppLayoutState layout) {
    final double screenEdgePadding = math.max(0.0, layout.screenEdgePadding);
    final double padding = math.max(0.0, layout.standardPadding);
    final double innerPadding = padding * 1.5;
    final double deleteButtonSize = math.min(56.0, math.max(48.0, layout.appBarHeight));
    final double imageSize = math.max(48.0, layout.width * 0.138);
    final double imageCornerRadius = math.min(layout.width * 0.1, imageSize / 2);

    return CartItemWidgetLayout(
      horizontalPadding: screenEdgePadding,
      cornerRadius: math.max(0.0, layout.cornerRadius) * 2,
      innerPadding: innerPadding,
      imageSize: imageSize,
      imageCornerRadius: imageCornerRadius,
      textPadding: EdgeInsets.symmetric(horizontal: screenEdgePadding, vertical: padding / 2),
      titleFontSize: layout.mediumFontSize,
      priceFontSize: layout.smallFontSize,
      deletingFontSize: layout.mediumFontSize,
      deleteButtonSize: deleteButtonSize,
      deleteIconSize: deleteButtonSize * 0.62,
      deleteButtonRightMargin: innerPadding + padding / 4,
      deleteButtonExpandedTopMargin: innerPadding / 2,
      deletingBlurSigma: innerPadding,
    );
  }

  @override
  List<Object?> get props => [
    horizontalPadding,
    cornerRadius,
    innerPadding,
    imageSize,
    imageCornerRadius,
    textPadding,
    titleFontSize,
    priceFontSize,
    deletingFontSize,
    deleteButtonSize,
    deleteIconSize,
    deleteButtonRightMargin,
    deleteButtonExpandedTopMargin,
    deletingBlurSigma,
  ];
}

@immutable
class CartItemWidgetState extends Equatable {
  final CartItemWidgetLayout layout;

  const CartItemWidgetState({required this.layout});

  factory CartItemWidgetState.fromLayout(AppLayoutState layout) =>
      CartItemWidgetState(layout: CartItemWidgetLayout.fromAppLayout(layout));

  CartItemWidgetState copyWith({CartItemWidgetLayout? layout}) => CartItemWidgetState(layout: layout ?? this.layout);

  @override
  List<Object?> get props => [layout];
}

class CartItemWidgetCubit extends Cubit<CartItemWidgetState> {
  final AppLayoutCubit _appLayoutCubit;
  late final StreamSubscription _layoutSubscription;

  CartItemWidgetCubit({required AppLayoutCubit layoutCubit})
    : _appLayoutCubit = layoutCubit,
      super(CartItemWidgetState.fromLayout(layoutCubit.state)) {
    _layoutSubscription = _appLayoutCubit.stream.listen(
      (layoutState) => _syncLayout(layoutState),
    );
  }

  void _syncLayout(AppLayoutState layout) => emit(
    state.copyWith(layout: CartItemWidgetLayout.fromAppLayout(layout)),
  );

  @override
  Future<void> close() {
    _layoutSubscription.cancel();
    return super.close();
  }
}
