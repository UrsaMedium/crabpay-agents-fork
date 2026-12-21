import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/global_graphic_driver.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/language_switch/language_switch_driver.dart';
import 'package:crabpay/views/main_screen/_sub/settings_sheet/driver/settings_sheet_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class MaterialSettingsSheet extends StatelessWidget {
  final SettingsSheetLayout layout;
  final Function(bool) onGraphicsToggled;
  final Function(bool) onLangChange;
  const MaterialSettingsSheet({
    super.key,
    required this.layout,
    required this.onGraphicsToggled,
    required this.onLangChange,
  });

  @override
  Widget build(BuildContext context) {
    final highGraphics = context.select<GlobalGraphicBloc, bool>(
      (bloc) => bloc.state.highGraphics,
    );
    final isEn = context.select<GlobalLanguageCubit, bool>(
      (bloc) => bloc.state.isEn,
    );
    return Center(
      heightFactor: 1.0,
      child: SizedBox(
        width: layout.sheetWidth,
        child: FrostedContainer(
          borderRadius: BorderRadius.vertical(top: Radius.circular(layout.topCornerRadius)),
          color: context.appColorScheme.surfaceContainer,
          constraints: BoxConstraints(minHeight: layout.sheetMinHeight),
          padding: layout.contentPadding,
          child: Column(
            mainAxisSize: .min,
            mainAxisAlignment: .center,
            children: [
              Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.highGraphics,
                      style: TextStyle(fontSize: layout.labelFontSize),
                    ),
                  ),
                  Switch(
                    value: highGraphics,
                    onChanged: (value) => onGraphicsToggled(value),
                  ),
                ],
              ),
              SizedBox(height: layout.rowSpacing),
              Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.turnOnEnglish,
                      style: TextStyle(fontSize: layout.labelFontSize),
                    ),
                  ),
                  LanguageSwitchDriver(
                    value: isEn,
                    width: layout.switchWidth,
                    height: layout.switchHeight,
                    semanticLabel: context.l10n.turnOnEnglish,
                    onChanged: (value) => onLangChange(value),
                  ),
                ],
              ),
              Divider(
                height: layout.dividerHeight,
                thickness: layout.dividerThickness,
                color: context.appColorScheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
