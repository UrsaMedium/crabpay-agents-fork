import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:material_ui/material_ui.dart';

typedef DialogOptionBulder<T> = Map<String, T> Function();

Future<String?> showOnInputDialog(BuildContext context, String title) {
  return showAppGenericDialogInputText<bool>(
    context: context,
    title: title,
    optionBuilder: () => {context.l10n.inputDialog: true, context.l10n.dismiss: false},
  );
}

Future<String?> showAppGenericDialogInputText<T>({
  required BuildContext context,
  required String title,
  required DialogOptionBulder<T> optionBuilder,
}) {
  final options = optionBuilder();
  return showDialog<String>(
    context: context,
    builder: (context) => _GenericTextInputDialog<T>(title: title, options: options),
  );
}

class _GenericTextInputDialog<T> extends StatefulWidget {
  final String title;
  final Map<String, T> options;
  const _GenericTextInputDialog({required this.title, required this.options});

  @override
  State<_GenericTextInputDialog<T>> createState() => _GenericTextInputDialogState<T>();
}

class _GenericTextInputDialogState<T> extends State<_GenericTextInputDialog<T>> {
  final TextEditingController _controller = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _errorText = context.l10n.fieldCannotBeEmpty);
      return;
    }
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.all(16),
      title: Text(
        widget.title,
        style: TextStyle(
          color: context.appColorScheme.primary,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        textAlign: .center,
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(errorText: _errorText),
        onChanged: (_) {
          if (_errorText != null) setState(() => _errorText = null);
        },
      ),
      actions: widget.options.keys.map((optionTitle) {
        final value = widget.options[optionTitle];
        return TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
          onPressed: () {
            if (value == true) {
              _submit();
            } else {
              Navigator.of(context).pop();
            }
          },
          child: Text(optionTitle),
        );
      }).toList(),
      actionsAlignment: MainAxisAlignment.center,
    );
  }
}
