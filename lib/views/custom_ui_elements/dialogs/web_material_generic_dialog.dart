import 'dart:math' as math;

import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:material_ui/material_ui.dart';

const double _dialogActionMinWidth = 100.0;
const double _dialogActionMinHeight = 48.0;

Future<T?> showWebMaterialAppGenericDialog<T>({
  required BuildContext context,
  required String title,
  required String message,
  required Map<String, dynamic> Function() optionBuilder,
}) {
  final options = optionBuilder();
  return showDialog<T>(
    context: context,
    builder: (context) {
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
          child: Padding(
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
                        title,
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
                const SizedBox(height: 12),
                Flexible(
                  child: SingleChildScrollView(
                    child: Text(
                      message,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 15, height: 1.4),
                    ),
                  ),
                ),
                if (options.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: options.entries.map((entry) {
                      final optionTitle = entry.key;
                      final value = entry.value;
                      final isPrimary = options.length == 1 || value == true;

                      return _WebMaterialDialogActionButton(
                        label: optionTitle,
                        isPrimary: isPrimary,
                        onPressed: () {
                          if (value != null) {
                            Navigator.of(context).pop<T>(value as T);
                          } else {
                            Navigator.of(context).pop<T>();
                          }
                        },
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _WebMaterialDialogActionButton extends StatelessWidget {
  const _WebMaterialDialogActionButton({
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
