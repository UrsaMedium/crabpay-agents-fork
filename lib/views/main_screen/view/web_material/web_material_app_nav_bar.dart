import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/driver/main_screen_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WebMaterialAppNavBar extends StatelessWidget {
  final Function(int) onTap;
  const WebMaterialAppNavBar({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final layout = context.select<MainScreenCubit, MainScreenLayout>(
      (cubit) => cubit.state.layout,
    );
    final currentIndex = context.select<MainScreenCubit, int>(
      (cubit) => cubit.state.page,
    );
    final double alignmentByX = -1 + (currentIndex * (2 / 3));
    final indicatorDuration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 250);
    final itemRadius = BorderRadius.circular(layout.navBarIndicatorCornerRadius);

    return Stack(
      children: [
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Container(
              height: layout.navBarScrimHeight * 1.3,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    context.appColorScheme.surfaceContainerLowest,
                    context.appColorScheme.surfaceContainerLowest.withValues(alpha: 0.8),
                    context.appColorScheme.surfaceContainerLowest.withValues(alpha: 0.5),
                    context.appColorScheme.surfaceContainerLowest.withValues(alpha: 0.1),
                    context.appColorScheme.surfaceContainerLowest.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Center(
          heightFactor: 1.0,
          child: FrostedContainer(
            width: layout.navBarWidth,
            height: layout.navBarHeight,
            margin: EdgeInsets.only(bottom: layout.navBarBottomMargin),
            borderRadius: BorderRadius.circular(layout.navBarCornerRadius),
            color: context.appColorScheme.surfaceContainerHighest,
            child: Stack(
              children: [
                AnimatedAlign(
                  duration: indicatorDuration,
                  curve: Curves.easeInOutCubic,
                  alignment: Alignment(alignmentByX, 0),
                  child: FractionallySizedBox(
                    widthFactor: .25,
                    heightFactor: 1,
                    child: Container(
                      margin: EdgeInsets.all(layout.navBarIndicatorInset),
                      decoration: BoxDecoration(
                        color: context.appColorScheme.secondaryContainer.withValues(alpha: .8),
                        borderRadius: BorderRadius.circular(layout.navBarIndicatorCornerRadius),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: layout.navBarContentTopPadding),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      WebMaterialAppNavBarItem(
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home_rounded,
                        label: context.l10n.navHome,
                        isSelected: currentIndex == 0,
                        onTap: () => onTap(0),
                        width: layout.navBarItemWidth,
                        iconSize: layout.navBarItemIconSize,
                        borderRadius: itemRadius,
                      ),
                      WebMaterialAppNavBarItem(
                        icon: Icons.storefront_outlined,
                        activeIcon: Icons.storefront_rounded,
                        label: context.l10n.navStore,
                        isSelected: currentIndex == 1,
                        onTap: () => onTap(1),
                        width: layout.navBarItemWidth,
                        iconSize: layout.navBarItemIconSize,
                        borderRadius: itemRadius,
                      ),
                      Builder(
                        builder: (context) {
                          final itemsCount = context.select<MainScreenCubit, int>(
                            (cubit) => cubit.state.userCartItemAmount,
                          );
                          final pendingOrders = context.select<MainScreenCubit, int>(
                            (cubit) => cubit.state.amountOfPendingOrders,
                          );
                          return Badge(
                            alignment: Alignment.center,
                            offset: const Offset(-16, 0),
                            backgroundColor: context.appColorScheme.secondary,
                            textColor: context.appColorScheme.onSecondary,
                            label: Text(
                              pendingOrders > 0 ? pendingOrders.toString() : '',
                            ),
                            isLabelVisible: pendingOrders > 0,
                            child: Badge(
                              alignment: Alignment.center,
                              offset: const Offset(16, -20),
                              backgroundColor: context.appColorScheme.error,
                              textColor: context.appColorScheme.onError,
                              label: Text(
                                itemsCount > 0 ? itemsCount.toString() : '',
                              ),
                              isLabelVisible: itemsCount > 0,
                              child: WebMaterialAppNavBarItem(
                                icon: Icons.shopping_cart_checkout_rounded,
                                label: context.l10n.navCart,
                                isSelected: currentIndex == 2,
                                onTap: () => onTap(2),
                                width: layout.navBarItemWidth,
                                iconSize: layout.navBarItemIconSize,
                                borderRadius: itemRadius,
                              ),
                            ),
                          );
                        },
                      ),
                      WebMaterialAppNavBarItem(
                        icon: Icons.support_agent_outlined,
                        activeIcon: Icons.support_agent_rounded,
                        label: context.l10n.navSupport,
                        isSelected: currentIndex == 3,
                        onTap: () => onTap(3),
                        width: layout.navBarItemWidth,
                        iconSize: layout.navBarItemIconSize,
                        borderRadius: itemRadius,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class WebMaterialAppNavBarItem extends StatelessWidget {
  final IconData icon;
  final IconData? activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final double width;
  final double iconSize;
  final BorderRadius borderRadius;
  const WebMaterialAppNavBarItem({
    super.key,
    required this.icon,
    this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.width,
    required this.iconSize,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            mouseCursor: SystemMouseCursors.click,
            borderRadius: borderRadius,
            child: SizedBox(
              width: width,
              height: double.infinity,
              child: Center(
                child: Icon(
                  isSelected ? (activeIcon ?? icon) : icon,
                  color: isSelected ? context.appColorScheme.primary : context.appColorScheme.onSurface,
                  size: iconSize,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
