import 'dart:math' as math;

import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/global_graphic_driver.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/language_switch/language_switch_driver.dart';
import 'package:crabpay/views/main_screen/_sub/settings_sheet/driver/settings_sheet_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialSettingsSheet extends StatelessWidget {
  final SettingsSheetLayout layout;
  final Function(bool) onGraphicsToggled;
  final Function(bool) onLangChange;

  const WebMaterialSettingsSheet({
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
      (cubit) => cubit.state.isEn,
    );
    final safeBottom = math.max(
      layout.contentPadding.bottom,
      MediaQuery.paddingOf(context).bottom + layout.contentPadding.top,
    );
    final resolvedPadding = layout.contentPadding.copyWith(bottom: safeBottom);

    return Center(
      heightFactor: 1.0,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: layout.sheetWidth),
        child: FrostedContainer(
          width: double.infinity,
          borderRadius: BorderRadius.vertical(top: Radius.circular(layout.topCornerRadius)),
          color: context.appColorScheme.surfaceContainer,
          constraints: BoxConstraints(minHeight: layout.sheetMinHeight),
          padding: resolvedPadding,
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(0.0, layout.sheetMinHeight - resolvedPadding.vertical),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MergeSemantics(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              context.l10n.highGraphics,
                              style: TextStyle(fontSize: layout.labelFontSize),
                            ),
                          ),
                          SizedBox(width: layout.rowSpacing),
                          Switch(
                            value: highGraphics,
                            materialTapTargetSize: MaterialTapTargetSize.padded,
                            onChanged: (value) => onGraphicsToggled(value),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: layout.rowSpacing),
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: math.max(48.0, layout.switchHeight)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            context.l10n.turnOnEnglish,
                            style: TextStyle(fontSize: layout.labelFontSize),
                          ),
                        ),
                        SizedBox(width: layout.rowSpacing),
                        ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 48.0, minHeight: 48.0),
                          child: Center(
                            child: LanguageSwitchDriver(
                              value: isEn,
                              width: layout.switchWidth,
                              height: layout.switchHeight,
                              semanticLabel: context.l10n.turnOnEnglish,
                              onChanged: (value) => onLangChange(value),
                            ),
                          ),
                        ),
                      ],
                    ),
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
