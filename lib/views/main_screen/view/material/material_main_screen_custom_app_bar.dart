import 'package:crabpay/core/backend/connection_monitoring/inner_monitor/connection_monitor_cubit.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/driver/main_screen_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MaterialMainScreenCustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final double height;

  /// Optional group key so this bar can share one blur pass with sibling chrome
  /// (the bottom nav bar) without pulling the [PageView] into the group.
  final BackdropKey? backdropKey;
  final VoidCallback onSettingsPressed;
  final VoidCallback onOrdersPressed;
  final VoidCallback onProfileIconPressed;
  const MaterialMainScreenCustomAppBar({
    super.key,
    this.height = kToolbarHeight,
    this.backdropKey,
    required this.onSettingsPressed,
    required this.onOrdersPressed,
    required this.onProfileIconPressed,
  });

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final layout = context.select<MainScreenCubit, MainScreenLayout>(
      (cubit) => cubit.state.layout,
    );
    final isLoggedIn = context.select<MainScreenCubit, bool>(
      (cubit) => cubit.state.isLoggedIn,
    );
    final profileIconButtonKey = context.read<MainScreenCubit>().state.profileIconButtonKey;
    final isOnline = context.select<ConnectionMonitorCubit, bool>(
      (cubit) => cubit.state.isOnline,
    );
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
            heightFactor: 1.0,
            child: SizedBox(
              width: layout.appBarWidth,
              height: layout.appBarHeight,
              child: FrostedBackdropGroup(
                backdropKey: backdropKey,
                child: FrostedContainer(
                  width: layout.appBarWidth,
                  height: layout.appBarHeight,
                  borderRadius: BorderRadius.circular(layout.appBarCornerRadius),
                  color: context.appColorScheme.surfaceContainerHigh,
                  child:
                      // !isOnline
                      //     ? Center(
                      //         child: Padding(
                      //           padding: EdgeInsets.symmetric(horizontal: layout.appBarTrailingGap),
                      //           child: Text(
                      //             context.l10n.noConnection,
                      //             maxLines: 1,
                      //             overflow: TextOverflow.ellipsis,
                      //             style: TextStyle(
                      //               color: context.appColorScheme.onErrorContainer,
                      //               fontSize: layout.appBarTitleFontSize,
                      //               fontWeight: FontWeight.w800,
                      //             ),
                      //           ),
                      //         ),
                      //       )
                      //     :
                      Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: layout.appBarTitlePadding,
                              child: isOnline
                                  ? Text(
                                      context.l10n.crabPay,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: context.appColorScheme.primary,
                                        fontSize: layout.appBarTitleFontSize,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    )
                                  : Row(
                                      children: [
                                        CircularProgressIndicator(),
                                        Text(
                                          '    ${context.l10n.noConnection}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: context.appColorScheme.onErrorContainer,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),

                          IconButton(
                            onPressed: onSettingsPressed,
                            icon: Icon(Icons.settings),
                            iconSize: layout.appBarIconSize,
                            padding: EdgeInsets.zero,
                            constraints: BoxConstraints(
                              minWidth: layout.appBarHeight,
                              minHeight: layout.appBarHeight,
                            ),
                          ),
                          if (isLoggedIn)
                            IconButton(
                              onPressed: onOrdersPressed,
                              icon: Icon(Icons.cases_rounded),
                              iconSize: layout.appBarIconSize,
                              padding: EdgeInsets.zero,
                              constraints: BoxConstraints(
                                minWidth: layout.appBarHeight,
                                minHeight: layout.appBarHeight,
                              ),
                            ),
                          isLoggedIn
                              ? IconButton(
                                  onPressed: onProfileIconPressed,
                                  icon: Icon(Icons.account_circle_rounded),
                                  iconSize: layout.appBarIconSize,
                                  padding: EdgeInsets.zero,
                                  constraints: BoxConstraints(
                                    minWidth: layout.appBarHeight,
                                    minHeight: layout.appBarHeight,
                                  ),
                                )
                              : IconButton(
                                  key: profileIconButtonKey,
                                  onPressed: onProfileIconPressed,
                                  icon: Icon(Icons.account_circle_outlined),
                                  iconSize: layout.appBarIconSize,
                                  padding: EdgeInsets.zero,
                                  constraints: BoxConstraints(
                                    minWidth: layout.appBarHeight,
                                    minHeight: layout.appBarHeight,
                                  ),
                                ),
                          SizedBox(width: layout.appBarTrailingGap),
                        ],
                      ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
