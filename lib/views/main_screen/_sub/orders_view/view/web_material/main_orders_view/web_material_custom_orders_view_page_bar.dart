import 'dart:math' as math;

import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialCustomOrdersViewPageBar extends StatelessWidget {
  final OrdersViewLayout layout;
  final Function(int) onPageSelected;

  const WebMaterialCustomOrdersViewPageBar({
    super.key,
    required this.layout,
    required this.onPageSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final selectedPage = context.select<OrdersViewCubit, int>((cubit) => cubit.state.page);
    final barHeight = math.max(layout.pageBarHeight, layout.minTapTargetSize);
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 250);
    final selectedIndex = selectedPage == 0 ? 0 : 1;

    return FrostedContainer(
      height: barHeight,
      borderRadius: BorderRadius.circular(layout.pageBarCornerRadius),
      color: colorScheme.surfaceContainerHigh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.maxWidth.isFinite ? constraints.maxWidth : layout.width;
          final tabWidth = availableWidth / 2;
          final indicatorWidth = math.max(
            0.0,
            tabWidth - layout.pageBarIndicatorHorizontalInset * 2,
          );
          final indicatorHeight = math.max(
            0.0,
            barHeight - layout.pageBarIndicatorVerticalInset * 2,
          );
          final indicatorStart = selectedIndex * tabWidth + layout.pageBarIndicatorHorizontalInset;

          return Stack(
            children: [
              AnimatedPositionedDirectional(
                duration: duration,
                curve: Curves.easeInOutCubic,
                start: indicatorStart,
                top: layout.pageBarIndicatorVerticalInset,
                width: indicatorWidth,
                height: indicatorHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer.withValues(alpha: .8),
                    borderRadius: BorderRadius.circular(layout.pageBarIndicatorCornerRadius),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _WebMaterialPageBarTab(
                      layout: layout,
                      label: context.l10n.beingDelivered,
                      isSelected: selectedIndex == 0,
                      onTap: () => onPageSelected(0),
                    ),
                  ),
                  Expanded(
                    child: _WebMaterialPageBarTab(
                      layout: layout,
                      label: context.l10n.delivered,
                      isSelected: selectedIndex == 1,
                      onTap: () => onPageSelected(1),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WebMaterialPageBarTab extends StatelessWidget {
  final OrdersViewLayout layout;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _WebMaterialPageBarTab({
    required this.layout,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;

    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        mouseCursor: SystemMouseCursors.click,
        borderRadius: BorderRadius.circular(layout.pageBarIndicatorCornerRadius),
        hoverColor: colorScheme.onSurface.withValues(alpha: .04),
        focusColor: colorScheme.primary.withValues(alpha: .08),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: layout.minTapTargetSize),
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: layout.pageBarIndicatorHorizontalInset),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: layout.pageBarFontSize,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? colorScheme.primary : colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
