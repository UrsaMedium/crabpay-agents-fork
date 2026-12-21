import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:material_ui/material_ui.dart';

typedef DialogOptionBulder<T> = Map<String, T> Function();

Future<T?> showAppGenericDialog<T>({
  required BuildContext context,
  required String title,
  required String message,
  required DialogOptionBulder optionBuilder,
  bool barrierDismissible = true,
}) {
  final options = optionBuilder();
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) {
      return AlertDialog(
        scrollable: true,
        insetPadding: const EdgeInsets.all(16),
        title: Text(
          title,
          style: TextStyle(
            color: context.appColorScheme.primary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          textAlign: .center,
        ),
        content: Text(message, textAlign: .center),
        actions: options.keys.map((optionTitle) {
          final value = options[optionTitle];
          return TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
            onPressed: () {
              if (value != null) {
                Navigator.of(context).pop(value);
              } else {
                Navigator.of(context).pop();
              }
            },
            child: Text(optionTitle),
          );
        }).toList(),
        actionsAlignment: MainAxisAlignment.center,
      );
    },
  );
}
