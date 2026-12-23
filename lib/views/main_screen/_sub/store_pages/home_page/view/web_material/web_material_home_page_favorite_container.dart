import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card/product_card_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/home_page/driver/home_page_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialHomePageFavoriteContainer extends StatelessWidget {
  const WebMaterialHomePageFavoriteContainer({super.key});

  @override
  Widget build(BuildContext context) {
    final userPreferences = context.select<HomePageCubit, List<Product>>(
      (cubit) => cubit.state.userPreferences ?? [],
    );
    final isInitialized = context.select<HomePageCubit, bool>(
      (cubit) => cubit.state.isInitialized,
    );
    final layout = context.select<HomePageCubit, HomePageLayout>(
      (cubit) => cubit.state.layout,
    );

    return Container(
      decoration: BoxDecoration(
        color: context.appColorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(layout.outerCornerRadius),
      ),
      width: layout.outerWidth,
      child: Padding(
        padding: EdgeInsets.all(layout.padding),
        child: isInitialized && userPreferences.isEmpty
            ? Center(
                child: Padding(
                  padding: layout.bannerPadding,
                  child: Text(
                    context.l10n.favoriteEmpty,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: layout.bannerFontSize,
                      fontWeight: FontWeight.w700,
                      color: context.appColorScheme.onSurface,
                    ),
                  ),
                ),
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: layout.gap,
                children: [
                  userPreferences.isNotEmpty
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ...List.generate(
                              (userPreferences.length + 1) ~/ 2,
                              (index) => Padding(
                                padding: EdgeInsets.only(
                                  top: index == 0 ? 0 : layout.gap,
                                ),
                                child: ProductCardDriver(
                                  product: userPreferences[index * 2],
                                  tag: '${userPreferences[index * 2].id}-favorite-$index',
                                  width: layout.colWidth,
                                  cornerRadius: layout.innerCornerRadius,
                                ),
                              ),
                            ),
                          ],
                        )
                      : !isInitialized
                      ? _WebFavoritePlaceholder(layout: layout)
                      : const SizedBox.shrink(),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isInitialized || (isInitialized && userPreferences.isNotEmpty))
                        _WebFavoriteTitleBanner(layout: layout),
                      if (userPreferences.isNotEmpty)
                        ...List.generate(
                          userPreferences.length ~/ 2,
                          (index) => Padding(
                            padding: EdgeInsets.only(
                              top: index == 0 ? 0 : layout.gap,
                            ),
                            child: ProductCardDriver(
                              product: userPreferences[index * 2 + 1],
                              tag: '${userPreferences[index * 2 + 1].id}-favorite-$index',
                              width: layout.colWidth,
                              cornerRadius: layout.innerCornerRadius,
                            ),
                          ),
                        ),
                      if (userPreferences.isEmpty && !isInitialized) _WebFavoritePlaceholder(layout: layout),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _WebFavoriteTitleBanner extends StatelessWidget {
  final HomePageLayout layout;

  const _WebFavoriteTitleBanner({required this.layout});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Container(
        width: layout.colWidth,
        margin: EdgeInsets.only(bottom: layout.gap),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(layout.innerCornerRadius),
          color: context.appColorScheme.surfaceContainerHighest,
        ),
        child: Center(
          child: Padding(
            padding: layout.bannerPadding,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                context.l10n.favorite,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: layout.bannerFontSize,
                  fontWeight: FontWeight.w700,
                  color: context.appColorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WebFavoritePlaceholder extends StatelessWidget {
  final HomePageLayout layout;

  const _WebFavoritePlaceholder({required this.layout});

  @override
  Widget build(BuildContext context) {
    return ShimeringPlaceHolderDriver(
      color: context.appColorScheme.surfaceContainerHigh,
      shimeringColor: context.appColorScheme.outline,
      cycleLongevityFactor: 278 * 10,
      height: layout.topRowHeight,
      width: layout.colWidth,
      cornerRadius: layout.innerCornerRadius,
    );
  }
}
