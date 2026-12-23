import 'dart:math' as math;

import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialCustomOrdersViewAppbar extends StatelessWidget implements PreferredSizeWidget {
  final OrdersViewLayout layout;
  final VoidCallback onBackButtonPressed;
  final VoidCallback changeSearchState;

  const WebMaterialCustomOrdersViewAppbar({
    super.key,
    required this.layout,
    required this.onBackButtonPressed,
    required this.changeSearchState,
  });

  @override
  Size get preferredSize => Size.fromHeight(layout.appBarPreferredHeight);

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final buttonSize = math.max(layout.appBarButtonSize, layout.minTapTargetSize);

    return Stack(
      children: [
        Container(
          height: layout.appBarScrimHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                colorScheme.surfaceContainerLowest,
                colorScheme.surfaceContainerLowest.withValues(alpha: 0),
              ],
            ),
          ),
        ),
        Padding(
          padding: layout.appBarPadding,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: layout.width),
              child: Builder(
                builder: (context) {
                  final isSearchOpen = context.select<OrdersViewCubit, bool>(
                    (cubit) => cubit.state.isSerchOpen,
                  );
                  return FrostedBackdropGroup(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      mainAxisSize: MainAxisSize.max,
                      spacing: layout.appBarItemSpacing,
                      children: [
                        FrostedContainer(
                          width: buttonSize,
                          height: buttonSize,
                          alignment: Alignment.center,
                          borderRadius: BorderRadius.circular(layout.appBarCornerRadius),
                          color: colorScheme.surfaceContainerHigh,
                          child: IconButton(
                            tooltip: context.l10n.back,
                            iconSize: layout.appBarIconSize,
                            padding: EdgeInsets.zero,
                            constraints: BoxConstraints(
                              minWidth: layout.minTapTargetSize,
                              minHeight: layout.minTapTargetSize,
                            ),
                            onPressed: onBackButtonPressed,
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                        ),
                        Expanded(
                          child: FrostedContainer(
                            constraints: BoxConstraints(minHeight: buttonSize),
                            padding: layout.appBarTitlePadding,
                            alignment: Alignment.centerLeft,
                            borderRadius: BorderRadius.circular(layout.appBarCornerRadius),
                            color: colorScheme.surfaceContainerHigh,
                            child: Text(
                              isSearchOpen ? context.l10n.search : context.l10n.orders,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colorScheme.primary,
                                fontSize: layout.appBarTitleFontSize,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        FrostedContainer(
                          width: buttonSize,
                          height: buttonSize,
                          alignment: Alignment.center,
                          borderRadius: BorderRadius.circular(layout.appBarCornerRadius),
                          color: colorScheme.surfaceContainerHigh,
                          child: IconButton(
                            tooltip: isSearchOpen ? context.l10n.close : context.l10n.search,
                            iconSize: layout.appBarIconSize,
                            padding: EdgeInsets.zero,
                            constraints: BoxConstraints(
                              minWidth: layout.minTapTargetSize,
                              minHeight: layout.minTapTargetSize,
                            ),
                            onPressed: changeSearchState,
                            icon: Icon(isSearchOpen ? Icons.close_rounded : Icons.search_rounded),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
