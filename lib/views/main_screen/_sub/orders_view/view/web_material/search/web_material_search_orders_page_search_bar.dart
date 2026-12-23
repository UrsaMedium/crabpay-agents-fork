import 'dart:math' as math;

import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/utilities.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialSearchOrdersPageSearchBar extends StatelessWidget {
  final OrdersViewLayout layout;
  final VoidCallback onSearchBarPressed;

  const WebMaterialSearchOrdersPageSearchBar({
    super.key,
    required this.layout,
    required this.onSearchBarPressed,
  });

  String _formattedDate(DateTime? date) {
    if (date == null) {
      return '';
    }
    final String converted = dateConversion(date.toString());
    return converted.length <= 12 ? converted : converted.substring(0, 12);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final fromDate = context.select<OrdersViewCubit, DateTime?>(
      (cubit) => cubit.state.fromDate,
    );
    final toDate = context.select<OrdersViewCubit, DateTime?>(
      (cubit) => cubit.state.toDate,
    );

    return Tooltip(
      message: context.l10n.tapHereToPickDates,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: context.l10n.tapHereToPickDates,
        child: FrostedContainer(
          constraints: BoxConstraints(
            minHeight: math.max(layout.searchBarMinHeight, layout.minTapTargetSize),
          ),
          borderRadius: BorderRadius.circular(layout.searchBarCornerRadius),
          color: colorScheme.surfaceContainerHigh,
          child: InkWell(
            onTap: onSearchBarPressed,
            mouseCursor: SystemMouseCursors.click,
            borderRadius: BorderRadius.circular(layout.searchBarCornerRadius),
            hoverColor: colorScheme.onSurface.withValues(alpha: .04),
            focusColor: colorScheme.primary.withValues(alpha: .08),
            child: Padding(
              padding: layout.searchBarPadding,
              child: Column(
                spacing: layout.searchBarSpacing,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.tapHereToPickDates,
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: layout.searchBarTitleFontSize,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Flexible(
                        child: Text(
                          '${context.l10n.from_date}: ${_formattedDate(fromDate)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: layout.searchBarDateFontSize,
                          ),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          '${context.l10n.to_date}: ${_formattedDate(toDate)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: layout.searchBarDateFontSize,
                          ),
                        ),
                      ),
                    ],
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
