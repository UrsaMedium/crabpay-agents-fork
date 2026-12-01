import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/driver/product_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MaterialProductViewAppbar extends StatelessWidget implements PreferredSizeWidget {
  final double height;
  final ProductViewLayout layout;
  final VoidCallback onBackButtonPressed;
  final VoidCallback onAdminProductPanelPressed;
  final VoidCallback onFavoritePressed;
  const MaterialProductViewAppbar({
    super.key,
    this.height = kToolbarHeight,
    required this.layout,
    required this.onBackButtonPressed,
    required this.onAdminProductPanelPressed,
    required this.onFavoritePressed,
  });

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final isPageReady = context.select<ProductViewCubit, bool>(
      (cubit) => cubit.state.isPageReady,
    );
    return AnimatedSwitcher(
      duration: Duration(milliseconds: 250),

      child: !isPageReady
          ? Text('')
          : Stack(
              children: [
                Container(
                  height: layout.topPadding * 2 + layout.padding / 2,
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
                  padding: EdgeInsets.only(
                    top: layout.topPadding,
                    left: layout.padding,
                    right: layout.padding,
                  ),
                  child: FrostedBackdropGroup(
                    child: Row(
                      mainAxisAlignment: .spaceBetween,
                      mainAxisSize: .max,
                      spacing: layout.padding / 2,
                      children: [
                        FrostedContainer(
                          width: layout.tapTargetSize,
                          height: layout.tapTargetSize,
                          alignment: Alignment.center,
                          borderRadius: BorderRadius.circular(layout.tapTargetSize / 2),
                          color: context.appColorScheme.surfaceContainerHigh,
                          child: IconButton(
                            iconSize: layout.appBarIconSize,
                            onPressed: onBackButtonPressed,
                            icon: Icon(Icons.arrow_back_rounded),
                          ),
                        ),
                        Row(
                          spacing: layout.padding,
                          children: [
                            if (context.read<ProductViewCubit>().state.isAdmin)
                              FrostedContainer(
                                width: layout.tapTargetSize,
                                height: layout.tapTargetSize,
                                alignment: Alignment.center,
                                borderRadius: BorderRadius.circular(layout.tapTargetSize / 2),
                                color: context.appColorScheme.surfaceContainerHigh,
                                child: IconButton(
                                  onPressed: onAdminProductPanelPressed,
                                  icon: const Icon(Icons.settings),
                                  color: context.appColorScheme.errorContainer,
                                ),
                              ),
                            FrostedContainer(
                              width: layout.tapTargetSize,
                              height: layout.tapTargetSize,
                              alignment: Alignment.center,
                              borderRadius: BorderRadius.circular(layout.tapTargetSize / 2),
                              color: context.appColorScheme.surfaceContainerHigh,
                              child: Builder(
                                builder: (context) {
                                  final isFavoriteLoading = context.select<ProductViewCubit, bool>(
                                    (cubit) => cubit.state.isFavoriteLoading,
                                  );
                                  final isFavorite = context.select<ProductViewCubit, bool>(
                                    (cubit) => cubit.state.isFavorite,
                                  );
                                  return IconButton(
                                    iconSize: layout.appBarIconSize,
                                    onPressed: onFavoritePressed,
                                    icon: isFavoriteLoading
                                        ? const CircularProgressIndicator()
                                        : Icon(
                                            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                            color: isFavorite ? Colors.red : null,
                                          ),
                                  );
                                },
                              ),
                            ),
                          ],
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
