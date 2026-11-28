import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/core/global_graphic_driver.dart';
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
                  final highGraphics = context.select<GlobalGraphicBloc, bool>(
                    (bloc) => bloc.state.highGraphics,
                  );
                  return Row(
                    mainAxisAlignment: .spaceBetween,
                    mainAxisSize: .max,
                    spacing: layout.appBarItemSpacing,
                    children: [
                      Stack(
                        children: [
                          Material(
                            borderRadius: .circular(layout.appBarCornerRadius),
                            clipBehavior: .antiAlias,
                            color: Colors.transparent,
                            child: BackdropFilter(
                              enabled: highGraphics,
                              filter: .blur(sigmaX: 12, sigmaY: 12),
                              child: Container(
                                height: layout.appBarButtonSize,
                                width: layout.appBarButtonSize,
                                decoration: BoxDecoration(
                                  color: context.appColorScheme.surfaceContainerHigh.withValues(
                                    alpha: highGraphics ? .5 : .97,
                                  ),
                                ),
                                child: IconButton(
                                  iconSize: layout.appBarIconSize,
                                  onPressed: onBackButtonPressed,
                                  icon: Icon(Icons.arrow_back_rounded),
                                ),
                              ),
                            ),
                          ),
                          IgnorePointer(
                            child: ShaderMask(
                              shaderCallback: (bounds) => LinearGradient(
                                begin: .topCenter,
                                end: .bottomCenter,
                                colors: [
                                  context.appColorScheme.outline.withValues(
                                    alpha: .2,
                                  ),
                                  context.appColorScheme.outline.withValues(
                                    alpha: .1,
                                  ),
                                  Colors.transparent,
                                  Colors.transparent,
                                  context.appColorScheme.outline.withValues(
                                    alpha: .1,
                                  ),
                                ],
                              ).createShader(bounds),
                              child: Container(
                                height: layout.appBarButtonSize,
                                width: layout.appBarButtonSize,
                                decoration: BoxDecoration(
                                  borderRadius: .circular(layout.appBarBorderCornerRadius),
                                  border: .all(color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Expanded(
                        child: Stack(
                          children: [
                            Material(
                              borderRadius: .circular(layout.appBarCornerRadius),
                              clipBehavior: .antiAlias,
                              color: Colors.transparent,
                              child: BackdropFilter(
                                enabled: highGraphics,
                                filter: .blur(sigmaX: 12, sigmaY: 12),
                                child: Container(
                                  padding: layout.appBarTitlePadding,
                                  alignment: .centerLeft,
                                  constraints: BoxConstraints(
                                    minHeight: layout.appBarButtonSize,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.appColorScheme.surfaceContainerHigh.withValues(
                                      alpha: highGraphics ? .5 : .97,
                                    ),
                                  ),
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
                            ),
                            IgnorePointer(
                              child: ShaderMask(
                                shaderCallback: (bounds) => LinearGradient(
                                  begin: .topCenter,
                                  end: .bottomCenter,
                                  colors: [
                                    context.appColorScheme.outline.withValues(
                                      alpha: .2,
                                    ),
                                    context.appColorScheme.outline.withValues(
                                      alpha: .1,
                                    ),
                                    Colors.transparent,
                                    Colors.transparent,
                                    context.appColorScheme.outline.withValues(
                                      alpha: .1,
                                    ),
                                  ],
                                ).createShader(bounds),
                                child: Container(
                                  constraints: BoxConstraints(
                                    minHeight: layout.appBarButtonSize,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: .circular(layout.appBarBorderCornerRadius),
                                    border: .all(color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Stack(
                        children: [
                          Material(
                            borderRadius: .circular(layout.appBarCornerRadius),
                            clipBehavior: .antiAlias,
                            color: Colors.transparent,
                            child: BackdropFilter(
                              enabled: highGraphics,
                              filter: .blur(sigmaX: 12, sigmaY: 12),
                              child: Container(
                                alignment: .center,
                                height: layout.appBarButtonSize,
                                width: layout.appBarButtonSize,
                                decoration: BoxDecoration(
                                  color: context.appColorScheme.surfaceContainerHigh.withValues(
                                    alpha: highGraphics ? .5 : .97,
                                  ),
                                ),
                                child: IconButton(
                                  iconSize: layout.appBarIconSize,
                                  onPressed: changeSearchState,
                                  icon: Icon(isSearchOpen ? Icons.close_rounded : Icons.search_rounded),
                                ),
                              ),
                            ),
                          ),
                          IgnorePointer(
                            child: ShaderMask(
                              shaderCallback: (bounds) => LinearGradient(
                                begin: .topCenter,
                                end: .bottomCenter,
                                colors: [
                                  context.appColorScheme.outline.withValues(
                                    alpha: .2,
                                  ),
                                  context.appColorScheme.outline.withValues(
                                    alpha: .1,
                                  ),
                                  Colors.transparent,
                                  Colors.transparent,
                                  context.appColorScheme.outline.withValues(
                                    alpha: .1,
                                  ),
                                ],
                              ).createShader(bounds),
                              child: Container(
                                height: layout.appBarButtonSize,
                                width: layout.appBarButtonSize,
                                decoration: BoxDecoration(
                                  borderRadius: .circular(layout.appBarBorderCornerRadius),
                                  border: .all(color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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
