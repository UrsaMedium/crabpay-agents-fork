import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/widget_factory/widget_factory_driver.dart';
import 'package:material_ui/material_ui.dart';

class MaterialRadioField extends StatelessWidget {
  final WidgetFactoryLayout layout;
  final String fieldName;
  final List<String> expectedData;
  final Map<String, double>? priceImages;
  final String? fieldDescription;
  final String? groupValue;
  final ValueChanged<String?> onChanged;
  const MaterialRadioField({
    super.key,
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
        InkWell(
          onTap: () => onChanged(each),
          child: Row(
            children: [
              Expanded(
                child: ListTile(
                  title: Text(each),
                  leading: Radio<String>(value: each),
                ),
              ),
              if (priceImages != null)
                Padding(
                  padding: EdgeInsets.only(right: layout.priceRightPadding),
                  child: Text(priceImages![each].toString()),
                ),
            ],
          ),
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

class MaterialDropdownField extends StatelessWidget {
  final WidgetFactoryLayout layout;
  final String fieldName;
  final List<String> expectedData;
  final String? fieldDescription;
  final TextEditingController controller;
  final ValueChanged<String?> onSelected;
  const MaterialDropdownField({
    super.key,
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

class MaterialInputField extends StatelessWidget {
  final WidgetFactoryLayout layout;
  final String fieldName;
  final String? fieldDescription;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const MaterialInputField({
    super.key,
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
