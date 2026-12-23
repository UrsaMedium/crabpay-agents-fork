import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/widget_factory/widget_factory_driver.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialRadioField extends StatelessWidget {
  final WidgetFactoryLayout layout;
  final String fieldName;
  final List<String> expectedData;
  final Map<String, double>? priceImages;
  final String? fieldDescription;
  final String? groupValue;
  final ValueChanged<String?> onChanged;

  const WebMaterialRadioField({
    super.key,
    required this.layout,
    required this.fieldName,
    required this.expectedData,
    required this.priceImages,
    required this.fieldDescription,
    required this.groupValue,
    required this.onChanged,
  });

  List<Widget> _choices(ColorScheme colors) {
    return [
      for (final String each in expectedData)
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Material(
            color: groupValue == each ? colors.primaryContainer.withValues(alpha: 0.25) : Colors.transparent,
            child: InkWell(
              onTap: () => onChanged(each),
              mouseCursor: SystemMouseCursors.click,
              hoverColor: colors.primary.withValues(alpha: 0.08),
              focusColor: colors.primary.withValues(alpha: 0.12),
              child: Row(
                children: [
                  Expanded(
                    child: ListTile(
                      title: Text(each),
                      leading: Radio<String>(value: each),
                    ),
                  ),
                  if (priceImages != null && priceImages![each] != null)
                    Padding(
                      padding: EdgeInsets.only(right: layout.priceRightPadding),
                      child: Text(priceImages![each].toString()),
                    ),
                ],
              ),
            ),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.appColorScheme;
    return Card(
      elevation: 8,
      clipBehavior: Clip.antiAlias,
      color: colors.surfaceContainerHigh.withValues(alpha: 0.8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(layout.cornerRadius),
        side: BorderSide(color: colors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Container(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: layout.radioHeaderPadding,
              child: Card(
                elevation: 2,
                color: colors.surfaceContainerHigh,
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
            _WebFieldDescription(
              description: fieldDescription!.trim(),
              padding: layout.radioDescriptionPadding,
              fontSize: layout.descriptionFontSize,
            ),
          RadioGroup<String>(
            groupValue: groupValue,
            onChanged: onChanged,
            child: Column(children: _choices(colors)),
          ),
        ],
      ),
    );
  }
}

class WebMaterialDropdownField extends StatelessWidget {
  final WidgetFactoryLayout layout;
  final String fieldName;
  final List<String> expectedData;
  final String? fieldDescription;
  final TextEditingController controller;
  final ValueChanged<String?> onSelected;

  const WebMaterialDropdownField({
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
    final ColorScheme colors = context.appColorScheme;
    final String description = (fieldDescription ?? '').trim();
    final bool hasDescription = description.isNotEmpty;
    return Card(
      elevation: 8,
      clipBehavior: Clip.antiAlias,
      color: colors.surfaceContainerHigh.withValues(alpha: 0.8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(layout.cornerRadius),
        side: BorderSide(color: colors.primary.withValues(alpha: 0.3)),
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
                  menuStyle: MenuStyle(
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(borderRadius: BorderRadius.circular(layout.cornerRadius)),
                    ),
                  ),
                  inputDecorationTheme: InputDecorationTheme(
                    filled: true,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(layout.cornerRadius),
                      borderSide: BorderSide(color: colors.primary, width: 1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(layout.cornerRadius),
                      borderSide: BorderSide(color: colors.primary, width: 2),
                    ),
                  ),
                  onSelected: onSelected,
                  controller: controller,
                  dropdownMenuEntries: [
                    for (final String each in expectedData) DropdownMenuEntry(value: each, label: each),
                  ],
                ),
                if (hasDescription)
                  _WebFieldDescription(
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

class WebMaterialInputField extends StatelessWidget {
  final WidgetFactoryLayout layout;
  final String fieldName;
  final String? fieldDescription;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const WebMaterialInputField({
    super.key,
    required this.layout,
    required this.fieldName,
    required this.fieldDescription,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.appColorScheme;
    final String description = (fieldDescription ?? '').trim();
    final bool hasDescription = description.isNotEmpty;
    return Card(
      elevation: 8,
      clipBehavior: Clip.antiAlias,
      color: colors.surfaceContainerHigh.withValues(alpha: 0.8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(layout.cornerRadius),
        side: BorderSide(color: colors.primary.withValues(alpha: 0.3)),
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
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(layout.cornerRadius),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(layout.cornerRadius),
                      borderSide: BorderSide(color: colors.primary, width: 1.5),
                    ),
                  ),
                  controller: controller,
                  onChanged: onChanged,
                  textInputAction: TextInputAction.done,
                  onTapOutside: (_) => FocusScope.of(context).unfocus(),
                ),
                if (hasDescription)
                  _WebFieldDescription(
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
class _WebFieldDescription extends StatelessWidget {
  final String description;
  final EdgeInsets padding;
  final double fontSize;

  const _WebFieldDescription({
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
            fontWeight: FontWeight.w400,
            color: context.appColorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }
}
