import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/global_graphic_driver.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/material_language_switch.dart';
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
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;
    return Center(
      heightFactor: 1.0,
      child: SizedBox(
        width: layout.sheetWidth,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: FrostedContainer(
            borderRadius: BorderRadius.vertical(top: Radius.circular(layout.topCornerRadius)),
            color: context.appColorScheme.surfaceContainer,
            constraints: BoxConstraints(minHeight: layout.sheetMinHeight),
            padding: layout.contentPadding,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: .min,
                mainAxisAlignment: .center,
                children: [
                  Container(
                    width: 36,
                    height: 4,
                    margin: EdgeInsets.only(bottom: layout.rowSpacing),
                    decoration: BoxDecoration(
                      color: context.appColorScheme.onSurfaceVariant.withValues(alpha: .4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  MergeSemantics(
                    child: Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            context.l10n.highGraphics,
                            style: TextStyle(fontSize: layout.labelFontSize),
                          ),
                        ),
                        Semantics(
                          label: context.l10n.highGraphics,
                          toggled: highGraphics,
                          child: Switch(
                            value: highGraphics,
                            onChanged: (value) => onGraphicsToggled(value),
                          ),
                        ),
                      ],
                    ),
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
                      LanguageSwitch(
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
        ),
      ),
    );
  }
}
