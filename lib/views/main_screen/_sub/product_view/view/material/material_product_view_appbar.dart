import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/core/global_graphic_driver.dart';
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
                  child: Builder(
                    builder: (context) {
                      final highGraphics = context.select<GlobalGraphicBloc, bool>(
                        (bloc) => bloc.state.highGraphics,
                      );
                      return Row(
                        mainAxisAlignment: .spaceBetween,
                        mainAxisSize: .max,
                        spacing: layout.padding / 2,
                        children: [
                          Stack(
                            children: [
                              Material(
                                borderRadius: .circular(layout.tapTargetSize / 2),
                                clipBehavior: .antiAlias,
                                color: Colors.transparent,
                                child: BackdropFilter(
                                  enabled: highGraphics,
                                  filter: .blur(sigmaX: 12, sigmaY: 12),
                                  child: Container(
                                    height: layout.tapTargetSize,
                                    width: layout.tapTargetSize,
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
                                    height: layout.tapTargetSize,
                                    width: layout.tapTargetSize,
                                    decoration: BoxDecoration(
                                      borderRadius: .circular(layout.gradientBarRadius),
                                      border: .all(color: Colors.white),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            spacing: layout.padding,
                            children: [
                              if (context.read<ProductViewCubit>().state.isAdmin)
                                Stack(
                                  children: [
                                    Material(
                                      borderRadius: .circular(layout.tapTargetSize / 2),
                                      clipBehavior: .antiAlias,
                                      color: Colors.transparent,
                                      child: BackdropFilter(
                                        enabled: highGraphics,
                                        filter: .blur(sigmaX: 12, sigmaY: 12),
                                        child: Container(
                                          alignment: .centerEnd,
                                          height: layout.tapTargetSize,
                                          width: layout.tapTargetSize,
                                          decoration: BoxDecoration(
                                            color: context.appColorScheme.surfaceContainerHigh.withValues(
                                              alpha: highGraphics ? .5 : .97,
                                            ),
                                          ),
                                          child: IconButton(
                                            onPressed: onAdminProductPanelPressed,
                                            icon: const Icon(Icons.settings),
                                            color: context.appColorScheme.errorContainer,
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
                                            context.appColorScheme.outline.withValues(alpha: .2),
                                            context.appColorScheme.outline.withValues(alpha: .1),
                                            Colors.transparent,
                                            Colors.transparent,
                                            context.appColorScheme.outline.withValues(alpha: .1),
                                          ],
                                        ).createShader(bounds),
                                        child: Container(
                                          height: layout.tapTargetSize,
                                          width: layout.tapTargetSize,
                                          decoration: BoxDecoration(
                                            borderRadius: .circular(layout.gradientBarRadius),
                                            border: .all(color: Colors.white),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              Stack(
                                children: [
                                  Material(
                                    borderRadius: .circular(layout.tapTargetSize / 2),
                                    clipBehavior: .antiAlias,
                                    color: Colors.transparent,
                                    child: BackdropFilter(
                                      enabled: highGraphics,
                                      filter: .blur(sigmaX: 12, sigmaY: 12),
                                      child: Container(
                                        alignment: .center,
                                        height: layout.tapTargetSize,
                                        width: layout.tapTargetSize,
                                        decoration: BoxDecoration(
                                          color: context.appColorScheme.surfaceContainerHigh.withValues(
                                            alpha: highGraphics ? .5 : .97,
                                          ),
                                        ),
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
                                    ),
                                  ),
                                  IgnorePointer(
                                    child: ShaderMask(
                                      shaderCallback: (bounds) => LinearGradient(
                                        begin: .topCenter,
                                        end: .bottomCenter,
                                        colors: [
                                          context.appColorScheme.outline.withValues(alpha: .2),
                                          context.appColorScheme.outline.withValues(alpha: .1),
                                          Colors.transparent,
                                          Colors.transparent,
                                          context.appColorScheme.outline.withValues(alpha: .1),
                                        ],
                                      ).createShader(bounds),
                                      child: Container(
                                        height: layout.tapTargetSize,
                                        width: layout.tapTargetSize,
                                        decoration: BoxDecoration(
                                          borderRadius: .circular(layout.gradientBarRadius),
                                          border: .all(color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
