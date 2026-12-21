import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/global_loading_screen/global_loading_screen_driver.dart';
import 'package:material_ui/material_ui.dart';

class MaterialGlobalLoadingOverlay extends StatelessWidget {
  final GlobalLoadingScreenLayout layout;

  const MaterialGlobalLoadingOverlay({super.key, required this.layout});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ModalBarrier(
          dismissible: false,
          color: context.appColorScheme.primary,
        ),
        Center(
          child: SizedBox(
            width: layout.indicatorSize,
            height: layout.indicatorSize,
            child: CircularProgressIndicator(
              strokeWidth: layout.indicatorStrokeWidth,
              valueColor: AlwaysStoppedAnimation<Color>(
                context.appColorScheme.onPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
