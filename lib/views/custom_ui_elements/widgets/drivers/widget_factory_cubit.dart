import 'dart:async';
import 'dart:math' as math;

import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Layout values for the dynamic admin/product field cards (radio, dropdown
/// and text input).
@immutable
class WidgetFactoryLayout extends Equatable {
  /// Corner radius of the field cards and of the inputs inside them.
  final double cornerRadius;

  /// Padding around the radio field title chip.
  final EdgeInsets radioHeaderPadding;

  /// Padding around the dropdown field title.
  final EdgeInsets dropdownHeaderPadding;

  /// Padding around the text-input field title.
  final EdgeInsets inputHeaderPadding;

  /// Padding inside the radio title chip.
  final double headerChipPadding;

  /// Padding around the dropdown / text input.
  final EdgeInsets fieldBodyPadding;

  /// Gap to the right of a radio option's price.
  final double priceRightPadding;

  /// Font size of the field titles.
  final double headerFontSize;

  /// Font size of the hint shown under/above a field.
  final double descriptionFontSize;

  /// Padding around the field body when a hint is also rendered below it.
  final EdgeInsets fieldBodyWithDescriptionPadding;

  /// Padding around a hint rendered below an input or dropdown field.
  final EdgeInsets bottomDescriptionPadding;

  /// Padding around a hint rendered above a radio field.
  final EdgeInsets radioDescriptionPadding;

  const WidgetFactoryLayout({
    required this.cornerRadius,
    required this.radioHeaderPadding,
    required this.dropdownHeaderPadding,
    required this.inputHeaderPadding,
    required this.headerChipPadding,
    required this.fieldBodyPadding,
    required this.priceRightPadding,
    required this.headerFontSize,
    required this.descriptionFontSize,
    required this.fieldBodyWithDescriptionPadding,
    required this.bottomDescriptionPadding,
    required this.radioDescriptionPadding,
  });

  factory WidgetFactoryLayout.fromAppLayout(AppLayoutState layout) {
    final double padding = math.max(0.0, layout.standardPadding);
    final double edge = math.max(0.0, layout.screenEdgePadding);

    return WidgetFactoryLayout(
      cornerRadius: math.max(0.0, layout.cornerRadius) * 1.5,
      radioHeaderPadding: EdgeInsets.only(top: edge, left: edge * 1.5, right: edge * 1.5),
      dropdownHeaderPadding: EdgeInsets.only(left: edge * 2, right: edge * 1.5),
      inputHeaderPadding: EdgeInsets.only(left: edge * 2, right: edge * 1.5, top: padding),
      headerChipPadding: padding,
      fieldBodyPadding: EdgeInsets.only(left: edge, right: edge, bottom: edge),
      priceRightPadding: edge,
      headerFontSize: layout.bigFontSize,
      descriptionFontSize: layout.smallFontSize,
      fieldBodyWithDescriptionPadding: EdgeInsets.only(left: edge, right: edge, bottom: padding),
      bottomDescriptionPadding: EdgeInsets.fromLTRB(edge * 1.25, 0, edge * 1.25, edge),
      radioDescriptionPadding: EdgeInsets.fromLTRB(edge * 1.5, padding / 2, edge * 1.5, padding / 2),
    );
  }

  @override
  List<Object?> get props => [
    cornerRadius,
    radioHeaderPadding,
    dropdownHeaderPadding,
    inputHeaderPadding,
    headerChipPadding,
    fieldBodyPadding,
    priceRightPadding,
    headerFontSize,
    descriptionFontSize,
    fieldBodyWithDescriptionPadding,
    bottomDescriptionPadding,
    radioDescriptionPadding,
  ];
}

@immutable
class WidgetFactoryState extends Equatable {
  final WidgetFactoryLayout layout;

  const WidgetFactoryState({required this.layout});

  factory WidgetFactoryState.fromLayout(AppLayoutState layout) =>
      WidgetFactoryState(layout: WidgetFactoryLayout.fromAppLayout(layout));

  WidgetFactoryState copyWith({WidgetFactoryLayout? layout}) => WidgetFactoryState(layout: layout ?? this.layout);

  @override
  List<Object?> get props => [layout];
}

class WidgetFactoryCubit extends Cubit<WidgetFactoryState> {
  final AppLayoutCubit _appLayoutCubit;
  late final StreamSubscription _layoutSubscription;

  WidgetFactoryCubit({required AppLayoutCubit layoutCubit})
    : _appLayoutCubit = layoutCubit,
      super(WidgetFactoryState.fromLayout(layoutCubit.state)) {
    _layoutSubscription = _appLayoutCubit.stream.listen(
      (layoutState) => _syncLayout(layoutState),
    );
  }

  void _syncLayout(AppLayoutState layout) => emit(
    state.copyWith(layout: WidgetFactoryLayout.fromAppLayout(layout)),
  );

  @override
  Future<void> close() {
    _layoutSubscription.cancel();
    return super.close();
  }
}
