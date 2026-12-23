import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/driver/product_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialProductViewAppbar extends StatelessWidget implements PreferredSizeWidget {
  final double height;
  final ProductViewLayout layout;
  final VoidCallback onBackButtonPressed;
  final VoidCallback onFavoritePressed;

  const WebMaterialProductViewAppbar({
    super.key,
    this.height = kToolbarHeight,
    required this.layout,
    required this.onBackButtonPressed,
    required this.onFavoritePressed,
  });

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final isPageReady = context.select<ProductViewCubit, bool>(
      (cubit) => cubit.state.isPageReady,
    );
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final colorScheme = context.appColorScheme;

    return AnimatedSwitcher(
      duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 250),
      child: !isPageReady
          ? const SizedBox.shrink(key: ValueKey('appbar_hidden'))
          : Stack(
              key: const ValueKey('appbar_visible'),
              children: [
                Container(
                  height: layout.topPadding * 2 + layout.padding / 2,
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
                  padding: EdgeInsets.only(
                    top: layout.topPadding,
                    left: layout.padding,
                    right: layout.padding,
                  ),
                  child: FrostedBackdropGroup(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      spacing: layout.padding / 2,
                      children: [
                        _CircularGlassIconButton(
                          size: layout.tapTargetSize,
                          iconSize: layout.appBarIconSize,
                          tooltip: context.l10n.back,
                          onPressed: onBackButtonPressed,
                          icon: Icon(
                            Icons.arrow_back_rounded,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        Builder(
                          builder: (context) {
                            final isFavoriteLoading = context.select<ProductViewCubit, bool>(
                              (cubit) => cubit.state.isFavoriteLoading,
                            );
                            final isFavorite = context.select<ProductViewCubit, bool>(
                              (cubit) => cubit.state.isFavorite,
                            );

                            return _CircularGlassIconButton(
                              size: layout.tapTargetSize,
                              iconSize: layout.appBarIconSize,
                              tooltip: context.l10n.favorite,
                              onPressed: onFavoritePressed,
                              icon: isFavoriteLoading
                                  ? SizedBox(
                                      width: layout.appBarIconSize * 0.75,
                                      height: layout.appBarIconSize * 0.75,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: colorScheme.onSurface,
                                      ),
                                    )
                                  : isFavorite
                                  ? Icon(
                                      Icons.favorite_rounded,
                                      color: colorScheme.error,
                                    )
                                  : Icon(
                                      Icons.favorite_border_rounded,
                                      color: colorScheme.onSurface,
                                    ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _CircularGlassIconButton extends StatelessWidget {
  final double size;
  final double iconSize;
  final String tooltip;
  final VoidCallback onPressed;
  final Widget icon;

  const _CircularGlassIconButton({
    required this.size,
    required this.iconSize,
    required this.tooltip,
    required this.onPressed,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    return FrostedContainer(
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(size / 2),
      color: colorScheme.surfaceContainerHigh,
      boxShadow: [
        BoxShadow(
          color: colorScheme.surfaceContainerLowest,
          blurRadius: 16,
          spreadRadius: 2,
          offset: const Offset(0, 2),
        ),
      ],
      child: Material(
        type: MaterialType.transparency,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          tooltip: tooltip,
          iconSize: iconSize,
          constraints: BoxConstraints.tightFor(width: size, height: size),
          padding: EdgeInsets.zero,
          style: IconButton.styleFrom(
            hoverColor: colorScheme.onSurface.withValues(alpha: 0.08),
            focusColor: colorScheme.onSurface.withValues(alpha: 0.12),
          ),
          onPressed: onPressed,
          icon: icon,
        ),
      ),
    );
  }
}
