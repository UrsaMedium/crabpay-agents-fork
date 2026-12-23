import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card/product_card_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card_horizontal/product_card_horizontal_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card_small/product_card_small_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/home_page/driver/home_page_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialHomePageFeaturedContainer extends StatelessWidget {
  const WebMaterialHomePageFeaturedContainer({super.key});

  @override
  Widget build(BuildContext context) {
    final featuredProducts = context.select<HomePageCubit, List<Product>>(
      (cubit) => cubit.state.featuredProducts ?? [],
    );
    final isInitialized = context.select<HomePageCubit, bool>(
      (cubit) => cubit.state.isInitialized,
    );
    final layout = context.select<HomePageCubit, HomePageLayout>(
      (cubit) => cubit.state.layout,
    );

    final Widget content;
    if (featuredProducts.isNotEmpty) {
      content = Padding(
        padding: EdgeInsets.all(layout.padding),
        child: Column(
          spacing: layout.gap,
          children: [
            _WebFeaturedTopRow(
              layout: layout,
              featuredProducts: featuredProducts,
            ),
            if (featuredProducts.length > 1)
              ProductCardHorizontalDriver(
                product: featuredProducts[1],
                tag: '${featuredProducts[1].id}-featuredProduct-1',
                height: layout.horizontalHeight,
                width: layout.innerWidth,
                cornerRadius: layout.innerCornerRadius,
              ),
          ],
        ),
      );
    } else if (!isInitialized) {
      content = _WebFeaturedPlaceholder(layout: layout);
    } else {
      content = Padding(
        padding: EdgeInsets.all(layout.padding),
        child: _WebFeaturedTitleBanner(layout: layout),
      );
    }

    return Container(
      width: layout.outerWidth,
      decoration: BoxDecoration(
        color: context.appColorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(layout.outerCornerRadius),
      ),
      child: content,
    );
  }
}

class _WebFeaturedTopRow extends StatelessWidget {
  final HomePageLayout layout;
  final List<Product> featuredProducts;

  const _WebFeaturedTopRow({
    required this.layout,
    required this.featuredProducts,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: layout.innerWidth,
      height: layout.topRowHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: layout.gap,
        children: [
          SizedBox(
            width: layout.colWidth,
            height: layout.topRowHeight,
            child: Column(
              spacing: layout.gap,
              children: [
                Expanded(child: _WebFeaturedTitleBanner(layout: layout)),
                ProductCardSmallDriver(
                  padding: layout.smallCardPadding,
                  product: featuredProducts[0],
                  tag: '${featuredProducts[0].id}-featuredProduct-0',
                  width: layout.colWidth,
                  cornerRadius: layout.innerCornerRadius,
                ),
              ],
            ),
          ),
          if (featuredProducts.length > 2)
            ProductCardDriver(
              product: featuredProducts[2],
              tag: '${featuredProducts[2].id}-featuredProduct-2',
              width: layout.colWidth,
              cornerRadius: layout.innerCornerRadius,
            ),
        ],
      ),
    );
  }
}

class _WebFeaturedTitleBanner extends StatelessWidget {
  final HomePageLayout layout;

  const _WebFeaturedTitleBanner({required this.layout});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Container(
        padding: layout.bannerPadding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(layout.innerCornerRadius),
          color: context.appColorScheme.onTertiaryContainer,
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              context.l10n.featuredndeals,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: layout.bannerFontSize,
                height: 1.05,
                fontWeight: FontWeight.w700,
                color: context.appColorScheme.tertiaryContainer,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WebFeaturedPlaceholder extends StatelessWidget {
  final HomePageLayout layout;

  const _WebFeaturedPlaceholder({required this.layout});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(layout.padding),
      child: Column(
        spacing: layout.gap,
        children: [
          SizedBox(
            width: layout.innerWidth,
            height: layout.topRowHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: layout.gap,
              children: [
                SizedBox(
                  width: layout.colWidth,
                  height: layout.topRowHeight,
                  child: Column(
                    spacing: layout.gap,
                    children: [
                      Expanded(child: _WebFeaturedTitleBanner(layout: layout)),
                      _WebFeaturedShimmerTile(
                        width: layout.colWidth,
                        height: layout.smallCardHeight,
                        cornerRadius: layout.innerCornerRadius,
                      ),
                    ],
                  ),
                ),
                _WebFeaturedShimmerTile(
                  width: layout.colWidth,
                  height: layout.topRowHeight,
                  cornerRadius: layout.innerCornerRadius,
                ),
              ],
            ),
          ),
          _WebFeaturedShimmerTile(
            width: layout.innerWidth,
            height: layout.horizontalHeight,
            cornerRadius: layout.innerCornerRadius,
          ),
        ],
      ),
    );
  }
}

class _WebFeaturedShimmerTile extends StatelessWidget {
  final double width;
  final double height;
  final double cornerRadius;

  const _WebFeaturedShimmerTile({
    required this.width,
    required this.height,
    required this.cornerRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ShimeringPlaceHolderDriver(
      color: context.appColorScheme.surfaceContainerHigh,
      shimeringColor: context.appColorScheme.outline,
      cycleLongevityFactor: 278 * 10,
      width: width,
      height: height,
      cornerRadius: cornerRadius,
    );
  }
}
