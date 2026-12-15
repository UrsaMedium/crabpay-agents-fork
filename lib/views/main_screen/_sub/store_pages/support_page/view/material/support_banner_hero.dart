import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:material_ui/material_ui.dart';

const String kSupportBannerHeroTag = 'support_banner_header';

Widget buildSupportBannerHeroShuttle({
  required BuildContext flightContext,
  required double cornerRadius,
}) {
  return IgnorePointer(
    child: FrostedContainer(
      borderRadius: BorderRadius.circular(cornerRadius),
      color: flightContext.appColorScheme.surfaceContainer,
    ),
  );
}
