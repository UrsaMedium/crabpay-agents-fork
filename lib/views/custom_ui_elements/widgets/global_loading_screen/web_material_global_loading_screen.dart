import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/global_loading_screen/global_loading_screen_driver.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialGlobalLoadingOverlay extends StatelessWidget {
  final GlobalLoadingScreenLayout layout;

  const WebMaterialGlobalLoadingOverlay({super.key, required this.layout});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final label = context.l10n.pleaseWait;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return Stack(
      children: [
        ModalBarrier(
          dismissible: false,
          color: colorScheme.primary,
          semanticsLabel: label,
        ),
        SafeArea(
          child: Center(
            child: Semantics(
              label: label,
              liveRegion: true,
              child: SizedBox(
                width: layout.indicatorSize,
                height: layout.indicatorSize,
                child: CircularProgressIndicator(
                  strokeWidth: layout.indicatorStrokeWidth,
                  value: disableAnimations ? 0.75 : null,
                  backgroundColor: disableAnimations ? colorScheme.onPrimary.withValues(alpha: 0.25) : null,
                  valueColor: AlwaysStoppedAnimation<Color>(colorScheme.onPrimary),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
