import 'package:crabpay/core/global_graphic_driver.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/main_screen/_sub/settings_sheet/driver/settings_sheet_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/settings_sheet/view/material/material_settings_sheet.dart';
import 'package:crabpay/views/main_screen/_sub/settings_sheet/view/web_material/web_material_settings_sheet.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsSheetDriver extends StatefulWidget {
  const SettingsSheetDriver({super.key});

  @override
  State<SettingsSheetDriver> createState() => _SettingsSheetDriverState();
}

class _SettingsSheetDriverState extends State<SettingsSheetDriver> {
  late final SettingsSheetCubit _settingsSheetCubit;

  @override
  void initState() {
    _settingsSheetCubit = SettingsSheetCubit(
      layoutCubit: context.read<AppLayoutCubit>(),
    );
    super.initState();
  }

  @override
  void dispose() {
    _settingsSheetCubit.close();
    super.dispose();
  }

  void _onGraphicsToggled(BuildContext context, bool toggle) {
    if (toggle) {
      context.read<GlobalGraphicBloc>().add(GlobalGraphicEventSetHigh());
    } else {
      context.read<GlobalGraphicBloc>().add(GlobalGraphicEventSetLow());
    }
  }

  void _onLangChange(BuildContext context, bool isEn) {
    context.read<GlobalLanguageCubit>().setEnLang(isEn: isEn);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _settingsSheetCubit,
      child: Builder(
        builder: (context) {
          final layout = context.select<SettingsSheetCubit, SettingsSheetLayout>(
            (cubit) => cubit.state.layout,
          );
          if (kIsWeb) {
            return WebMaterialSettingsSheet(
              layout: layout,
              onGraphicsToggled: (toggle) => _onGraphicsToggled(context, toggle),
              onLangChange: (isEn) => _onLangChange(context, isEn),
            );
          }

          final materialAndroidView = MaterialSettingsSheet(
            layout: layout,
            onGraphicsToggled: (toggle) => _onGraphicsToggled(context, toggle),
            onLangChange: (isEn) => _onLangChange(context, isEn),
          );

          if (defaultTargetPlatform == TargetPlatform.iOS) {
            // TODO(platform-ui): iOS (Cupertino) UI
            return materialAndroidView;
          }
          // Material Android UI
          return materialAndroidView;
        },
      ),
    );
  }
}
