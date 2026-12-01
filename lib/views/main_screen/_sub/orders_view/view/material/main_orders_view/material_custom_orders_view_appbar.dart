import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MaterialCustomOrdersViewAppbar extends StatelessWidget implements PreferredSizeWidget {
  final OrdersViewLayout layout;
  final VoidCallback onBackButtonPressed;
  final VoidCallback changeSearchState;
  const MaterialCustomOrdersViewAppbar({
    super.key,
    required this.layout,
    required this.onBackButtonPressed,
    required this.changeSearchState,
  });

  @override
  Size get preferredSize => Size.fromHeight(layout.appBarPreferredHeight);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: layout.appBarScrimHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: .topCenter,
              end: .bottomCenter,
              colors: [
                context.appColorScheme.surfaceContainerLowest,
                context.appColorScheme.surfaceContainerLowest.withValues(alpha: 0),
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
                      mainAxisAlignment: .spaceBetween,
                      mainAxisSize: .max,
                      spacing: layout.appBarItemSpacing,
                      children: [
                        FrostedContainer(
                          width: layout.appBarButtonSize,
                          height: layout.appBarButtonSize,
                          alignment: Alignment.center,
                          borderRadius: BorderRadius.circular(layout.appBarCornerRadius),
                          color: context.appColorScheme.surfaceContainerHigh,
                          child: IconButton(
                            iconSize: layout.appBarIconSize,
                            onPressed: onBackButtonPressed,
                            icon: Icon(Icons.arrow_back_rounded),
                          ),
                        ),
                        Expanded(
                          child: FrostedContainer(
                            constraints: BoxConstraints(
                              minHeight: layout.appBarButtonSize,
                            ),
                            padding: layout.appBarTitlePadding,
                            alignment: .centerLeft,
                            borderRadius: BorderRadius.circular(layout.appBarCornerRadius),
                            color: context.appColorScheme.surfaceContainerHigh,
                            child: Text(
                              isSearchOpen ? context.l10n.search : context.l10n.orders,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: context.appColorScheme.primary,
                                fontSize: layout.appBarTitleFontSize,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        FrostedContainer(
                          width: layout.appBarButtonSize,
                          height: layout.appBarButtonSize,
                          alignment: Alignment.center,
                          borderRadius: BorderRadius.circular(layout.appBarCornerRadius),
                          color: context.appColorScheme.surfaceContainerHigh,
                          child: IconButton(
                            iconSize: layout.appBarIconSize,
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
