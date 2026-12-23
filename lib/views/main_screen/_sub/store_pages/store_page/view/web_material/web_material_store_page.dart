import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card_small/product_card_small_driver.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/driver/store_search_bar_driver.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/store_page/driver/store_page_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialStorePage extends StatelessWidget {
  final Future<void> Function() reFresher;
  final void Function(String) onCategoryViewOpen;
  final void Function(List<Product>) onSearchSubmitedCallBack;
  final void Function(String categoryTag, ScrollMetrics metrics) onCarouselMetricsChanged;

  const WebMaterialStorePage({
    super.key,
    required this.reFresher,
    required this.onCategoryViewOpen,
    required this.onSearchSubmitedCallBack,
    required this.onCarouselMetricsChanged,
  });

  @override
  Widget build(BuildContext context) {
    final layout = context.select<StorePageCubit, StorePageLayout>(
      (cubit) => cubit.state.layout,
    );
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: layout.pageWidth),
        child: Scaffold(
          body: Stack(
            alignment: Alignment.topRight,
            children: [
              RefreshIndicator(
                edgeOffset: layout.topPadding,
                onRefresh: reFresher,
                child: Padding(
                  padding: layout.listHorizontalPadding,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: SizedBox(height: layout.listTopSpacerHeight),
                      ),
                      SliverList.builder(
                        itemCount: StorePageCubit.categoryTags.length,
                        itemBuilder: (context, index) => _WebCategoryCard(
                          index: index,
                          layout: layout,
                          onCategoryViewOpen: onCategoryViewOpen,
                          onCarouselMetricsChanged: onCarouselMetricsChanged,
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: SizedBox(height: layout.listBottomSpacerHeight),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: layout.searchBarPadding,
                child: StoreSearchBarDriver(
                  products:
                      context.select<StorePageCubit, List<Product>?>(
                        (cubit) => cubit.state.products,
                      ) ??
                      const <Product>[],
                  onSearchSubmitedCallBack: onSearchSubmitedCallBack,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WebCategoryCard extends StatelessWidget {
  final int index;
  final StorePageLayout layout;
  final void Function(String) onCategoryViewOpen;
  final void Function(String categoryTag, ScrollMetrics metrics) onCarouselMetricsChanged;

  const _WebCategoryCard({
    required this.index,
    required this.layout,
    required this.onCategoryViewOpen,
    required this.onCarouselMetricsChanged,
  });

  @override
  Widget build(BuildContext context) {
    final subTag = StorePageCubit.categoryTags[index];
    final allProducts = context.select<StorePageCubit, List<Product>?>(
      (cubit) => cubit.state.products,
    );
    final products = (allProducts ?? const <Product>[]).where((element) => element.category == subTag).toList(growable: false);
    final cardBorderRadius = BorderRadius.circular(layout.outerCornerRadius);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: layout.categoryCardMargin,
      shape: RoundedRectangleBorder(borderRadius: cardBorderRadius),
      surfaceTintColor: context.appColorScheme.primary,
      color: context.appColorScheme.surfaceContainerHigh,
      child: InkWell(
        borderRadius: cardBorderRadius,
        onTap: () => onCategoryViewOpen(subTag),
        child: Column(
          children: [
            Padding(
              padding: layout.categoryHeaderPadding,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      index == 0 ? context.l10n.mobileGames : context.l10n.services,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.appColorScheme.secondary,
                        fontSize: layout.categoryTitleFontSize,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: layout.categoryCarouselHeight,
              width: layout.outerWidth,
              child: Padding(
                padding: layout.categoryCarouselPadding,
                child: Stack(
                  alignment: AlignmentDirectional.bottomEnd,
                  children: [
                    if (allProducts == null)
                      _WebCategoryCarouselLoading(layout: layout)
                    else if (products.isEmpty)
                      Center(
                        child: Text(
                          context.l10n.noData,
                          style: TextStyle(
                            color: context.appColorScheme.onSurfaceVariant,
                            fontSize: layout.categoryMoreButtonFontSize,
                          ),
                        ),
                      )
                    else
                      NotificationListener<ScrollNotification>(
                        onNotification: (notification) {
                          if (notification.depth == 0) {
                            onCarouselMetricsChanged(subTag, notification.metrics);
                          }
                          return false;
                        },
                        child: NotificationListener<ScrollMetricsNotification>(
                          onNotification: (notification) {
                            if (notification.depth == 0) {
                              onCarouselMetricsChanged(subTag, notification.metrics);
                            }
                            return false;
                          },
                          child: ListView.builder(
                            itemCount: products.length,
                            scrollDirection: Axis.horizontal,
                            itemExtent: layout.categoryCarouselItemExtent,
                            itemBuilder: (context, itemIndex) => BlocSelector<StorePageCubit, StorePageState, bool>(
                              selector: (state) {
                                final range = state.visibleCarouselRanges[subTag];
                                return range != null && itemIndex >= range.start && itemIndex <= range.end;
                              },
                              builder: (context, isFullyVisible) => HeroMode(
                                enabled: isFullyVisible,
                                child: ProductCardSmallDriver(
                                  product: products[itemIndex],
                                  tag: subTag,
                                  width: layout.categoryProductWidth,
                                  padding: 0,
                                  margin: layout.categoryProductMargin,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: layout.categoryMoreButtonOuterPadding,
                      child: Row(
                        children: [
                          const Spacer(),
                          Hero(
                            tag: '$subTag+dummy',
                            createRectTween: (begin, end) => MaterialRectArcTween(begin: begin, end: end),
                            child: const Text(''),
                          ),
                          Hero(
                            tag: subTag,
                            createRectTween: (begin, end) => MaterialRectArcTween(begin: begin, end: end),
                            child: Material(
                              type: MaterialType.transparency,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(layout.categoryMoreButtonCornerRadius),
                                onTap: () => onCategoryViewOpen(subTag),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                                  child: Center(
                                    widthFactor: 1,
                                    heightFactor: 1,
                                    child: FrostedContainer(
                                      highGraphics: false,
                                      borderRadius: BorderRadius.circular(layout.categoryMoreButtonCornerRadius),
                                      padding: layout.categoryMoreButtonPadding,
                                      color: context.appColorScheme.secondaryContainer,
                                      border: const FrostedBorderStyle.none(),
                                      child: Text(
                                        context.l10n.more,
                                        style: TextStyle(
                                          fontSize: layout.categoryMoreButtonFontSize,
                                          color: context.appColorScheme.onSecondaryContainer,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WebCategoryCarouselLoading extends StatelessWidget {
  final StorePageLayout layout;

  const _WebCategoryCarouselLoading({required this.layout});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => ListView.builder(
        itemCount: 4,
        scrollDirection: Axis.horizontal,
        itemExtent: layout.categoryCarouselItemExtent,
        itemBuilder: (context, _) => Padding(
          padding: EdgeInsets.symmetric(horizontal: layout.categoryProductMargin),
          child: ShimeringPlaceHolderDriver(
            width: layout.categoryProductWidth,
            height: constraints.maxHeight,
            cornerRadius: layout.outerCornerRadius / 2,
            color: context.appColorScheme.surfaceContainerHighest,
            shimeringColor: context.appColorScheme.outline,
            cycleLongevityFactor: 278 * 10,
          ),
        ),
      ),
    );
  }
}
