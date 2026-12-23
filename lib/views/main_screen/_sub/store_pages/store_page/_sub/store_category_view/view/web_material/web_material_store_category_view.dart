import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card/product_card_driver.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/driver/store_category_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/driver/store_search_bar_driver.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialStoreCategoryView extends StatelessWidget {
  final String tag;
  final List<Product> products;
  final StoreCategoryLayout layout;
  final bool isKeyboardVisible;
  final Function(List<Product>) onSearchSubmitedCallBack;
  final Function(bool) setCanPopState;
  final VoidCallback popToStore;

  const WebMaterialStoreCategoryView({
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
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final effectiveGridPadding = layout.gridPadding.copyWith(
      bottom: layout.gridPadding.bottom + layout.backButtonSize + layout.itemTopSpacing + keyboardInset,
    );

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: layout.pageWidth),
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: FrostedBackdropGroup(
            child: Stack(
              alignment: .topRight,
              children: [
                CustomScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    if (products.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            context.l10n.noData,
                            style: TextTheme.of(context).titleMedium?.copyWith(
                              color: context.appColorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: effectiveGridPadding,
                        sliver: SliverCrossAxisGroup(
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
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: layout.searchBarPadding,
                  child: Hero(
                    tag: tag,
                    createRectTween: (begin, end) => MaterialRectArcTween(begin: begin, end: end),
                    child: StoreSearchBarDriver(
                      products: products,
                      onSearchSubmitedCallBack: (prdcts) => onSearchSubmitedCallBack(prdcts),
                    ),
                  ),
                ),
                Positioned(
                  right: layout.backButtonPadding.right,
                  bottom: layout.backButtonPadding.bottom + keyboardInset,
                  child: Hero(
                    tag: '$tag+dummy',
                    createRectTween: (begin, end) => MaterialRectArcTween(begin: begin, end: end),
                    child: _WebStoreCategoryBackButton(
                      size: layout.backButtonSize,
                      iconSize: layout.backButtonIconSize,
                      boxShadow: [
                        BoxShadow(
                          color: context.appColorScheme.surfaceContainerLowest,
                          blurRadius: 16,
                          spreadRadius: 2,
                          offset: const Offset(0, 2),
                        ),
                      ],
                      onPressed: popToStore,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular, translucent back button matching the app glass style with web
/// tooltip, hover, and focus affordances.
class _WebStoreCategoryBackButton extends StatelessWidget {
  final double size;
  final double iconSize;
  final List<BoxShadow>? boxShadow;
  final VoidCallback onPressed;

  const _WebStoreCategoryBackButton({
    required this.size,
    required this.iconSize,
    required this.boxShadow,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FrostedContainer(
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(size / 2),
      color: context.appColorScheme.surfaceContainerHigh,
      boxShadow: boxShadow,
      child: Material(
        type: MaterialType.transparency,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          tooltip: context.l10n.back,
          iconSize: iconSize,
          constraints: BoxConstraints(minWidth: size, minHeight: size),
          onPressed: onPressed,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
    );
  }
}
