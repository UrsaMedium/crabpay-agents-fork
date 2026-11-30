import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/global_graphic_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/product_card.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/driver/store_category_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/driver/store_search_bar_driver.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class MaterialStoreCategoryView extends StatelessWidget {
  final String tag;
  final List<Product> products;
  final StoreCategoryLayout layout;
  final bool isKeyboardVisible;
  final Function(List<Product>) onSearchSubmitedCallBack;
  final Function(bool) setCanPopState;
  final VoidCallback popToStore;
  const MaterialStoreCategoryView({
    super.key,
    required this.tag,
    required this.products,
    required this.layout,
    required this.onSearchSubmitedCallBack,
    required this.setCanPopState,
    required this.isKeyboardVisible,
    required this.popToStore,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: layout.pageWidth,
        child: Scaffold(
          body: Stack(
            alignment: .topRight,
            children: [
              CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: layout.gridPadding,
                    sliver: Builder(
                      builder: (context) {
                        return SliverCrossAxisGroup(
                          slivers: [
                            SliverPadding(
                              padding: .only(right: layout.columnHalfGap),
                              sliver: SliverList.builder(
                                itemCount: (products.length + 1) ~/ 2,
                                itemBuilder: (context, index) => Padding(
                                  padding: EdgeInsets.only(top: layout.itemTopSpacing),
                                  child: ProductCardDriver(
                                    product: products[index * 2],
                                    tag: '${products[index * 2].id}-$tag',
                                    width: layout.cardWidth,
                                    cornerRadius: layout.cardCornerRadius,
                                  ),
                                ),
                              ),
                            ),
                            SliverPadding(
                              padding: .only(left: layout.columnHalfGap),
                              sliver: SliverList.builder(
                                itemCount: products.length ~/ 2,
                                itemBuilder: (context, index) => Padding(
                                  padding: EdgeInsets.only(
                                    top: index == 0 ? layout.staggeredFirstItemTopOffset : layout.itemTopSpacing,
                                  ),
                                  child: ProductCardDriver(
                                    product: products[index * 2 + 1],
                                    tag: '${products[index * 2 + 1].id}-$tag',
                                    width: layout.cardWidth,
                                    cornerRadius: layout.cardCornerRadius,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
              Padding(
                padding: layout.searchBarPadding,
                child: Hero(
                  tag: tag,
                  createRectTween: (begin, end) => MaterialRectArcTween(begin: begin, end: end),
                  child: MaterialStoreSearchBarDriver(
                    products: products,
                    onSearchSubmitedCallBack: (prdcts) => onSearchSubmitedCallBack(prdcts),
                  ),
                ),
              ),
              if (!isKeyboardVisible)
                Positioned(
                  left: layout.backButtonPadding.left,
                  bottom: layout.gridPadding.bottom,
                  child: _StoreCategoryBackButton(
                    size: layout.backButtonSize,
                    iconSize: layout.backButtonIconSize,
                    onPressed: popToStore,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Circular, transparent back button matching the app glass style: a
/// `BackdropFilter` surface (only when high graphics are enabled) topped with a
/// `ShaderMask` outer ring.
class _StoreCategoryBackButton extends StatelessWidget {
  final double size;
  final double iconSize;
  final VoidCallback onPressed;
  const _StoreCategoryBackButton({
    required this.size,
    required this.iconSize,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final highGraphics = context.select<GlobalGraphicBloc, bool>((bloc) => bloc.state.highGraphics);
    return Stack(
      children: [
        Material(
          borderRadius: .circular(size / 2),
          clipBehavior: .antiAlias,
          color: Colors.transparent,
          child: BackdropFilter(
            enabled: highGraphics,
            filter: .blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              height: size,
              width: size,
              decoration: BoxDecoration(
                color: context.appColorScheme.surfaceContainerHigh.withValues(
                  alpha: highGraphics ? .5 : .97,
                ),
              ),
              child: IconButton(
                iconSize: iconSize,
                onPressed: onPressed,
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
                context.appColorScheme.outline.withValues(alpha: .2),
                context.appColorScheme.outline.withValues(alpha: .1),
                Colors.transparent,
                Colors.transparent,
                context.appColorScheme.outline.withValues(alpha: .1),
              ],
            ).createShader(bounds),
            child: Container(
              height: size,
              width: size,
              decoration: BoxDecoration(
                borderRadius: .circular(size / 2 - 2),
                border: .all(color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
