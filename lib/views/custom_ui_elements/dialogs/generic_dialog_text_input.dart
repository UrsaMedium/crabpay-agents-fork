import 'package:crabpay/views/custom_ui_elements/dialogs/web_material_generic_dialog_text_input.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';

typedef DialogOptionBulder<T> = Map<String, T> Function();

Future<String?> showOnInputDialog(BuildContext context, String title) {
  return showAppGenericDialogInputText(
    context: context,
    title: title,
    optionBuilder: () => {context.l10n.inputDialog: true, context.l10n.dismiss: false},
  );
}

Future<String?> showAppGenericDialogInputText<T>({
  required BuildContext context,
  required String title,
  required DialogOptionBulder optionBuilder,
}) {
  if (kIsWeb) {
    return showWebMaterialAppGenericDialogInputText<T>(
      context: context,
      title: title,
      optionBuilder: optionBuilder,
    );
  }
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    // TODO(platform-ui): iOS (Cupertino) UI
    return _showMaterialAppGenericDialogInputText<T>(
      context: context,
      title: title,
      optionBuilder: optionBuilder,
    );
  }
  // Material Android UI
  return _showMaterialAppGenericDialogInputText<T>(
    context: context,
    title: title,
    optionBuilder: optionBuilder,
  );
}

Future<String?> _showMaterialAppGenericDialogInputText<T>({
  required BuildContext context,
  required String title,
  required DialogOptionBulder optionBuilder,
}) {
  TextEditingController typedValue = TextEditingController();
  final options = optionBuilder();
  return showDialog<String>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(
          title,
          style: TextStyle(
            color: context.appColorScheme.primary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          textAlign: .center,
        ),
        content: TextField(
          controller: typedValue,
          onChanged: (value) => typedValue,
        ),
        actions: options.keys.map((optionTitle) {
          final value = options[optionTitle];
          return SizedBox(
            width: 100.0,
            child: TextButton(
              onPressed: () {
                if (value == true && typedValue.text.trim() != '') {
                  context.pop(typedValue.text);
                } else {
                  context.pop();
                }
              },
              child: Text(optionTitle),
            ),
          );
        }).toList(),
        actionsAlignment: MainAxisAlignment.center,
      );
    },
  );
}
