import 'dart:math' as math;

import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:material_ui/material_ui.dart';

const double _dialogActionMinWidth = 100.0;
const double _dialogActionMinHeight = 48.0;

Future<String?> showWebMaterialAppGenericDialogInputText<T>({
  required BuildContext context,
  required String title,
  required Map<String, dynamic> Function() optionBuilder,
}) {
  final options = optionBuilder();
  return showDialog<String>(
    context: context,
    builder: (context) {
      return _WebMaterialGenericDialogTextInput(title: title, options: options);
    },
  );
}

class _WebMaterialGenericDialogTextInput extends StatefulWidget {
  const _WebMaterialGenericDialogTextInput({required this.title, required this.options});

  final String title;
  final Map<String, dynamic> options;

  @override
  State<_WebMaterialGenericDialogTextInput> createState() => _WebMaterialGenericDialogTextInputState();
}

class _WebMaterialGenericDialogTextInputState extends State<_WebMaterialGenericDialogTextInput> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _hasSubmitOption => widget.options.values.any((value) => value == true);

  void _handleSubmitted(String _) {
    if (_hasSubmitOption && _controller.text.trim().isNotEmpty) {
      Navigator.of(context).pop(_controller.text);
    }
  }

  void _handleOptionPressed(dynamic value) {
    if (value == true && _controller.text.trim().isNotEmpty) {
      Navigator.of(context).pop(_controller.text);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final maxWidth = math.min(AppLayoutConfig().maxWidth - 32.0, 460.0);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(globalCornerRadius),
        side: BorderSide(color: colorScheme.outline.withValues(alpha: .1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const SizedBox(width: _dialogActionMinHeight),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: context.l10n.close,
                    constraints: const BoxConstraints(
                      minWidth: _dialogActionMinHeight,
                      minHeight: _dialogActionMinHeight,
                    ),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: _handleSubmitted,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: colorScheme.surfaceContainerLowest,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: colorScheme.primaryFixed),
                    borderRadius: BorderRadius.circular(inRadius),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: colorScheme.primaryFixed),
                    borderRadius: BorderRadius.circular(inRadius),
                  ),
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _controller,
                    builder: (context, value, child) {
                      if (value.text.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return IconButton(
                        onPressed: _controller.clear,
                        tooltip: context.l10n.close,
                        constraints: const BoxConstraints(
                          minWidth: _dialogActionMinHeight,
                          minHeight: _dialogActionMinHeight,
                        ),
                        icon: const Icon(Icons.clear_rounded),
                      );
                    },
                  ),
                ),
              ),
              if (widget.options.isNotEmpty) ...[
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: widget.options.entries.map((entry) {
                    final optionTitle = entry.key;
                    final value = entry.value;
                    final isPrimary = widget.options.length == 1 || value == true;

                    return _WebMaterialDialogInputActionButton(
                      label: optionTitle,
                      isPrimary: isPrimary,
                      onPressed: () => _handleOptionPressed(value),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WebMaterialDialogInputActionButton extends StatelessWidget {
  const _WebMaterialDialogInputActionButton({
    required this.label,
    required this.isPrimary,
    required this.onPressed,
  });

  final String label;
  final bool isPrimary;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    if (isPrimary) {
      return ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(_dialogActionMinWidth, _dialogActionMinHeight),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(inRadius)),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      );
    }

    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: colorScheme.primary,
        minimumSize: const Size(_dialogActionMinWidth, _dialogActionMinHeight),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(inRadius)),
      ),
      child: Text(label),
    );
  }
}
