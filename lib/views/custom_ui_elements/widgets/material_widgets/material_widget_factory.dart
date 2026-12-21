import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/drivers/widget_factory_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

final double blurLevel = 50;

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
  String? _groupValue;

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
          return _MaterialRadioField(
            layout: layout,
            fieldName: widget.feildName,
            expectedData: widget.expectedData,
            priceImages: widget.priceImages,
            fieldDescription: widget.fieldDescription,
            groupValue: _groupValue,
            onChanged: radioReacts,
          );
        },
      ),
    );
  }
}

class _MaterialRadioField extends StatelessWidget {
  final WidgetFactoryLayout layout;
  final String fieldName;
  final List<String> expectedData;
  final Map<String, double>? priceImages;
  final String? fieldDescription;
  final String? groupValue;
  final ValueChanged<String?> onChanged;
  const _MaterialRadioField({
    required this.layout,
    required this.fieldName,
    required this.expectedData,
    required this.priceImages,
    required this.fieldDescription,
    required this.groupValue,
    required this.onChanged,
  });

  List<Widget> _choices() {
    return [
      for (final each in expectedData)
        Row(
          children: [
            Expanded(
              child: ListTile(
                onTap: () => onChanged(each),
                title: Text(each, maxLines: 2, overflow: TextOverflow.ellipsis),
                leading: Radio<String>(value: each),
              ),
            ),
            if (priceImages != null && priceImages!.containsKey(each))
              Padding(
                padding: EdgeInsets.only(right: layout.priceRightPadding),
                child: Text(formatRubPrice(priceImages![each] ?? 0)),
              ),
          ],
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      clipBehavior: Clip.antiAlias,
      color: context.appColorScheme.surfaceContainerHigh.withValues(alpha: .8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(layout.cornerRadius),
        side: BorderSide(
          color: context.appColorScheme.primary.withValues(alpha: .3),
        ),
      ),
      child: Column(
        children: [
          Container(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: layout.radioHeaderPadding,
              child: Card(
                elevation: 2,
                color: context.appColorScheme.surfaceContainerHigh,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(layout.cornerRadius),
                ),
                child: Padding(
                  padding: EdgeInsets.all(layout.headerChipPadding),
                  child: Text(fieldName, style: TextStyle(fontSize: layout.headerFontSize)),
                ),
              ),
            ),
          ),
          if ((fieldDescription ?? '').trim().isNotEmpty)
            _FieldDescription(
              description: fieldDescription!.trim(),
              padding: layout.radioDescriptionPadding,
              fontSize: layout.descriptionFontSize,
            ),
          RadioGroup<String>(
            groupValue: groupValue,
            onChanged: onChanged,
            child: Column(children: _choices()),
          ),
        ],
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
          return _MaterialDropdownField(
            layout: layout,
            fieldName: widget.fieldName,
            expectedData: widget.expectedData,
            fieldDescription: widget.fieldDescription,
            controller: _selectedItem,
            onSelected: _onSelected,
          );
        },
      ),
    );
  }
}

class _MaterialDropdownField extends StatelessWidget {
  final WidgetFactoryLayout layout;
  final String fieldName;
  final List<String> expectedData;
  final String? fieldDescription;
  final TextEditingController controller;
  final ValueChanged<String?> onSelected;
  const _MaterialDropdownField({
    required this.layout,
    required this.fieldName,
    required this.expectedData,
    required this.fieldDescription,
    required this.controller,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final description = (fieldDescription ?? '').trim();
    final hasDescription = description.isNotEmpty;
    return Card(
      elevation: 8,
      clipBehavior: Clip.antiAlias,
      color: context.appColorScheme.surfaceContainerHigh.withValues(alpha: .8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(layout.cornerRadius),
        side: BorderSide(
          color: context.appColorScheme.primary.withValues(alpha: .3),
        ),
      ),
      child: Column(
        children: [
          Container(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: layout.dropdownHeaderPadding,
              child: Padding(
                padding: EdgeInsets.all(layout.headerChipPadding),
                child: Text(fieldName, style: TextStyle(fontSize: layout.headerFontSize)),
              ),
            ),
          ),
          Padding(
            padding: hasDescription ? layout.fieldBodyWithDescriptionPadding : layout.fieldBodyPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownMenu<String>(
                  expandedInsets: EdgeInsets.zero,
                  requestFocusOnTap: false,
                  menuHeight: 280,
                  textStyle: const TextStyle(fontSize: 16),
                  inputDecorationTheme: InputDecorationTheme(
                    filled: true,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(layout.cornerRadius),
                      borderSide: BorderSide(
                        color: context.appColorScheme.primary,
                        width: 1,
                      ),
                    ),
                  ),
                  onSelected: onSelected,
                  controller: controller,
                  dropdownMenuEntries: [
                    for (final each in expectedData) DropdownMenuEntry(value: each, label: each),
                  ],
                ),
                if (hasDescription)
                  _FieldDescription(
                    description: description,
                    padding: layout.bottomDescriptionPadding,
                    fontSize: layout.descriptionFontSize,
                  ),
              ],
            ),
          ),
        ],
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
          return _MaterialInputField(
            layout: layout,
            fieldName: widget.fieldName,
            fieldDescription: widget.fieldDescription,
            controller: _textFieldController,
            onChanged: _onChanged,
          );
        },
      ),
    );
  }
}

class _MaterialInputField extends StatelessWidget {
  final WidgetFactoryLayout layout;
  final String fieldName;
  final String? fieldDescription;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _MaterialInputField({
    required this.layout,
    required this.fieldName,
    required this.fieldDescription,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final description = (fieldDescription ?? '').trim();
    final hasDescription = description.isNotEmpty;
    return Card(
      elevation: 8,
      clipBehavior: Clip.antiAlias,
      color: context.appColorScheme.surfaceContainerHigh.withValues(alpha: .8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(layout.cornerRadius),
        side: BorderSide(
          color: context.appColorScheme.primary.withValues(alpha: .3),
        ),
      ),
      child: Column(
        children: [
          Container(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: layout.inputHeaderPadding,
              child: Text(fieldName, style: TextStyle(fontSize: layout.headerFontSize)),
            ),
          ),
          Padding(
            padding: hasDescription ? layout.fieldBodyWithDescriptionPadding : layout.fieldBodyPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  style: const TextStyle(fontSize: 16),
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(layout.cornerRadius),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  controller: controller,
                  onChanged: onChanged,
                ),
                if (hasDescription)
                  _FieldDescription(
                    description: description,
                    padding: layout.bottomDescriptionPadding,
                    fontSize: layout.descriptionFontSize,
                  ),
              ],
            ),
          ),
        ],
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

/// Small hint rendered above a radio field or below an input / dropdown field.
class _FieldDescription extends StatelessWidget {
  final String description;
  final EdgeInsets padding;
  final double fontSize;
  const _FieldDescription({
    required this.description,
    required this.padding,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          description,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: .w400,
            color: context.appColorScheme.onSurface.withValues(alpha: .7),
          ),
        ),
      ),
    );
  }
}
