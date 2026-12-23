import 'dart:async';
import 'dart:math' as math;

import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/widget_factory/material_widget_factory.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/widget_factory/web_material_widget_factory.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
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

//radio ---------------------------------------------------------------------------------------------------------------------
class RadioConstructor extends StatefulWidget {
  final Function(String, String) collectedDataBridge;
  final List<String> expectedData;
  final String feildName;
  final Map<String, double>? priceImages;
  final bool isCupertino;
  final String? fieldDescription;
  const RadioConstructor({
    super.key,
    required this.expectedData,
    required this.feildName,
    required this.collectedDataBridge,
    this.priceImages,
    this.fieldDescription,
    required this.isCupertino,
  });

  @override
  State<RadioConstructor> createState() => _RadioConstructorState();
}

class _RadioConstructorState extends State<RadioConstructor> {
  late final WidgetFactoryCubit _widgetFactoryCubit;
  late String? _groupValue = '';

  @override
  void initState() {
    _widgetFactoryCubit = WidgetFactoryCubit(
      layoutCubit: context.read<AppLayoutCubit>(),
    );
    super.initState();
  }

  @override
  void dispose() {
    _widgetFactoryCubit.close();
    super.dispose();
  }

  void radioReacts(String? value) {
    if (value == null) return;
    setState(() {
      _groupValue = value;
      widget.collectedDataBridge(widget.feildName, value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _widgetFactoryCubit,
      child: Builder(
        builder: (context) {
          final layout = context.select<WidgetFactoryCubit, WidgetFactoryLayout>(
            (cubit) => cubit.state.layout,
          );
          if (kIsWeb) {
            return WebMaterialRadioField(
              layout: layout,
              fieldName: widget.feildName,
              expectedData: widget.expectedData,
              priceImages: widget.priceImages,
              fieldDescription: widget.fieldDescription,
              groupValue: _groupValue,
              onChanged: radioReacts,
            );
          }
          final materialAndroidView = MaterialRadioField(
            layout: layout,
            fieldName: widget.feildName,
            expectedData: widget.expectedData,
            priceImages: widget.priceImages,
            fieldDescription: widget.fieldDescription,
            groupValue: _groupValue,
            onChanged: radioReacts,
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

//dropdown menu ---------------------------------------------------------------------------------------------------------------------
class DropdownMenuConstructor extends StatefulWidget {
  final Function(String, String) collectedDataBridge;
  final List<String> expectedData;
  final String fieldName;
  final bool isCupertino;
  final String? fieldDescription;
  const DropdownMenuConstructor({
    super.key,
    required this.expectedData,
    required this.fieldName,
    required this.collectedDataBridge,
    this.fieldDescription,
    required this.isCupertino,
  });

  @override
  State<DropdownMenuConstructor> createState() => _DropdownMenuConstructorState();
}

class _DropdownMenuConstructorState extends State<DropdownMenuConstructor> {
  late final WidgetFactoryCubit _widgetFactoryCubit;
  final TextEditingController _selectedItem = TextEditingController();
  String selected = '';

  @override
  void initState() {
    _widgetFactoryCubit = WidgetFactoryCubit(
      layoutCubit: context.read<AppLayoutCubit>(),
    );
    super.initState();
  }

  @override
  void dispose() {
    _widgetFactoryCubit.close();
    _selectedItem.dispose();
    super.dispose();
  }

  void _onSelected(String? value) {
    if (value == null) return;
    setState(() {
      selected = value;
      widget.collectedDataBridge(widget.fieldName, value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _widgetFactoryCubit,
      child: Builder(
        builder: (context) {
          final layout = context.select<WidgetFactoryCubit, WidgetFactoryLayout>(
            (cubit) => cubit.state.layout,
          );
          if (kIsWeb) {
            return WebMaterialDropdownField(
              layout: layout,
              fieldName: widget.fieldName,
              expectedData: widget.expectedData,
              fieldDescription: widget.fieldDescription,
              controller: _selectedItem,
              onSelected: _onSelected,
            );
          }
          final materialAndroidView = MaterialDropdownField(
            layout: layout,
            fieldName: widget.fieldName,
            expectedData: widget.expectedData,
            fieldDescription: widget.fieldDescription,
            controller: _selectedItem,
            onSelected: _onSelected,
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

//inputField ---------------------------------------------------------------------------------------------------------------------
class InputFieldConstructor extends StatefulWidget {
  final Function(String, String) collectedDataBridge;
  final BuildContext context;
  final String fieldName;
  final List<String> expectedData;
  final bool isCupertino;
  final String? fieldDescription;
  const InputFieldConstructor({
    super.key,
    required this.context,
    required this.fieldName,
    required this.expectedData,
    required this.collectedDataBridge,
    this.fieldDescription,
    required this.isCupertino,
  });

  @override
  State<InputFieldConstructor> createState() => _InputFieldConstructorState();
}

class _InputFieldConstructorState extends State<InputFieldConstructor> {
  late final WidgetFactoryCubit _widgetFactoryCubit;
  final TextEditingController _textFieldController = TextEditingController();

  @override
  void initState() {
    _widgetFactoryCubit = WidgetFactoryCubit(
      layoutCubit: context.read<AppLayoutCubit>(),
    );
    super.initState();
  }

  @override
  void dispose() {
    _widgetFactoryCubit.close();
    _textFieldController.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    widget.collectedDataBridge(
      widget.fieldName,
      _textFieldController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _widgetFactoryCubit,
      child: Builder(
        builder: (context) {
          final layout = context.select<WidgetFactoryCubit, WidgetFactoryLayout>(
            (cubit) => cubit.state.layout,
          );
          if (kIsWeb) {
            return WebMaterialInputField(
              layout: layout,
              fieldName: widget.fieldName,
              fieldDescription: widget.fieldDescription,
              controller: _textFieldController,
              onChanged: _onChanged,
            );
          }
          final materialAndroidView = MaterialInputField(
            layout: layout,
            fieldName: widget.fieldName,
            fieldDescription: widget.fieldDescription,
            controller: _textFieldController,
            onChanged: _onChanged,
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

//appbuilder ---------------------------------------------------------------------------------------------------------------------
Widget theAppWidgetBuilder({
  required Function(String, String) collectedDataBridge,
  required BuildContext context,
  required String fieldName,
  required String handler,
  Map<String, double>? priceImages,
  List<String>? expectedData,
  String? fieldDescription,
  required bool isCupertino,
}) {
  Map<String, double> pricing = {};
  if (priceImages != null) {
    for (var each in priceImages.keys) {
      pricing[each] = priceImages[each]!;
    }
  }

  switch (handler) {
    case 'InputField': // pass the name of entered data
      return InputFieldConstructor(
        collectedDataBridge: (p0, p1) => collectedDataBridge(p0, p1),
        context: context,
        fieldName: fieldName,
        expectedData: expectedData ?? ['User data'],
        fieldDescription: fieldDescription,
        isCupertino: isCupertino,
      );
    case 'RadioList': // pass map of option name : option
      return RadioConstructor(
        priceImages: priceImages,
        collectedDataBridge: (p0, p1) => collectedDataBridge(p0, p1),
        expectedData: expectedData ?? ['error'],
        feildName: fieldName,
        fieldDescription: fieldDescription,
        isCupertino: isCupertino,
      );
    case 'DropdownList': // pass map of option name : option
      return DropdownMenuConstructor(
        collectedDataBridge: (p0, p1) => collectedDataBridge(p0, p1),
        expectedData: expectedData ?? ['error'],
        fieldName: fieldName,
        fieldDescription: fieldDescription,
        isCupertino: isCupertino,
      );
    default:
      return Text(context.l10n.error);
  }
}
