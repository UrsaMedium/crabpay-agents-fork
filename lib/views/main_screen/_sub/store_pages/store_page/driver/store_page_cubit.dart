import 'dart:async';
import 'dart:math' as math;

import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_state.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Inclusive index range of the carousel cards that are *fully* inside the
/// horizontal viewport. `end < start` means nothing is fully visible.
typedef CarouselVisibleRange = ({int start, int end});

/// Cards are laid out in fixed-width slots: `cardWidth + cardMargin * 2` each.
/// A card only counts as visible when its whole card (not just its image) is
/// inside `[scrollOffset, scrollOffset + viewportWidth]`.
@visibleForTesting
CarouselVisibleRange computeFullyVisibleCarouselRange({
  required double scrollOffset,
  required double viewportWidth,
  required double cardWidth,
  required double cardMargin,
  required int itemCount,
  double epsilon = 0.5,
}) {
  const CarouselVisibleRange empty = (start: 0, end: -1);
  if (itemCount <= 0 || viewportWidth <= 0) return empty;
  final double itemExtent = cardWidth + cardMargin * 2;
  if (itemExtent <= 0 || cardWidth <= 0) return empty;

  final int start = math.min(
    itemCount,
    math.max(0, ((scrollOffset - cardMargin - epsilon) / itemExtent).ceil()),
  );
  final int end = math.min(
    itemCount - 1,
    math.max(-1, ((scrollOffset + viewportWidth - cardWidth - cardMargin + epsilon) / itemExtent).floor()),
  );
  return (start: start, end: end);
}

/// Every layout value the store page needs, derived once per layout sync so the
/// views can render them without any arithmetic.
@immutable
class StorePageLayout extends Equatable {
  /// Scales the category-carousel product cards; 1.6 = +60%.
  static const double categoryCardScale = 1.6;

  /// Platform safe area at the top of the screen.
  final double topPadding;

  /// Platform safe area at the bottom of the screen.
  final double bottomPadding;

  /// Full page width, capped by the app layout.
  final double pageWidth;

  /// Width of the centered content column.
  final double outerWidth;
  final double outerCornerRadius;

  /// Inner content padding.
  final double padding;

  /// Horizontal padding of the product list.
  final EdgeInsets listHorizontalPadding;

  /// Empty space above the first card so it clears the app bar and search bar.
  final double listTopSpacerHeight;

  /// Empty space below the last card so it clears the bottom nav bar.
  final double listBottomSpacerHeight;

  /// Placement of the floating search bar.
  final EdgeInsets searchBarPadding;

  final EdgeInsets categoryCardMargin;
  final EdgeInsets categoryHeaderPadding;
  final double categoryTitleFontSize;
  final double categoryCarouselHeight;
  final EdgeInsets categoryCarouselPadding;
  final double categoryProductWidth;
  final double categoryProductMargin;
  final double categoryCarouselItemExtent;
  final double categoryCarouselViewportWidth;
  final EdgeInsets categoryMoreButtonOuterPadding;
  final EdgeInsets categoryMoreButtonPadding;
  final double categoryMoreButtonCornerRadius;
  final double categoryMoreButtonFontSize;

  const StorePageLayout({
    required this.topPadding,
    required this.bottomPadding,
    required this.pageWidth,
    required this.outerWidth,
    required this.outerCornerRadius,
    required this.padding,
    required this.listHorizontalPadding,
    required this.listTopSpacerHeight,
    required this.listBottomSpacerHeight,
    required this.searchBarPadding,
    required this.categoryCardMargin,
    required this.categoryHeaderPadding,
    required this.categoryTitleFontSize,
    required this.categoryCarouselHeight,
    required this.categoryCarouselPadding,
    required this.categoryProductWidth,
    required this.categoryProductMargin,
    required this.categoryCarouselItemExtent,
    required this.categoryCarouselViewportWidth,
    required this.categoryMoreButtonOuterPadding,
    required this.categoryMoreButtonPadding,
    required this.categoryMoreButtonCornerRadius,
    required this.categoryMoreButtonFontSize,
  });

  factory StorePageLayout.fromAppLayout(AppLayoutState layout) {
    final double topPadding = math.max(0.0, layout.pageTopPadding);
    final double bottomPadding = math.max(0.0, layout.pageBottomPadding);
    final double appBarHeight = math.max(0.0, layout.appBarHeight);
    final double screenEdgePadding = math.max(0.0, layout.screenEdgePadding);
    final double padding = math.max(0.0, layout.standardPadding);
    final double outerWidth = math.max(0.0, layout.width - screenEdgePadding * 2);
    final double outerCornerRadius = math.max(0.0, layout.cornerRadius);
    final double categoryProductWidth = outerWidth / 8 * categoryCardScale;
    final double categoryProductMargin = padding / 4;
    final double categoryCarouselPadding = outerCornerRadius / 3;

    return StorePageLayout(
      topPadding: topPadding,
      bottomPadding: bottomPadding,
      pageWidth: math.max(0.0, layout.width),
      outerWidth: outerWidth,
      outerCornerRadius: outerCornerRadius,
      padding: padding,
      listHorizontalPadding: EdgeInsets.symmetric(horizontal: screenEdgePadding),
      listTopSpacerHeight: topPadding + appBarHeight + padding * 2,
      listBottomSpacerHeight: bottomPadding + padding,
      searchBarPadding: EdgeInsets.only(top: topPadding + padding, left: screenEdgePadding),
      categoryCardMargin: EdgeInsets.only(bottom: screenEdgePadding * 2),
      categoryHeaderPadding: EdgeInsets.only(left: screenEdgePadding, right: screenEdgePadding, top: padding),
      categoryTitleFontSize: layout.bigFontSize,
      categoryCarouselHeight: outerWidth * 1.6 / 8 * categoryCardScale,
      categoryCarouselPadding: EdgeInsets.all(categoryCarouselPadding),
      categoryProductWidth: categoryProductWidth,
      categoryProductMargin: categoryProductMargin,
      categoryCarouselItemExtent: categoryProductWidth + categoryProductMargin * 2,
      categoryCarouselViewportWidth: math.max(0.0, outerWidth - categoryCarouselPadding * 2),
      categoryMoreButtonOuterPadding: EdgeInsets.symmetric(horizontal: padding, vertical: padding / 4),
      categoryMoreButtonPadding: EdgeInsets.symmetric(horizontal: screenEdgePadding, vertical: padding),
      categoryMoreButtonCornerRadius: layout.cornerRadius,
      categoryMoreButtonFontSize: layout.mediumFontSize,
    );
  }

  @override
  List<Object?> get props => [
    topPadding,
    bottomPadding,
    pageWidth,
    outerWidth,
    outerCornerRadius,
    padding,
    listHorizontalPadding,
    listTopSpacerHeight,
    listBottomSpacerHeight,
    searchBarPadding,
    categoryCardMargin,
    categoryHeaderPadding,
    categoryTitleFontSize,
    categoryCarouselHeight,
    categoryCarouselPadding,
    categoryProductWidth,
    categoryProductMargin,
    categoryCarouselItemExtent,
    categoryCarouselViewportWidth,
    categoryMoreButtonOuterPadding,
    categoryMoreButtonPadding,
    categoryMoreButtonCornerRadius,
    categoryMoreButtonFontSize,
  ];
}

@immutable
class StorePageState extends Equatable {
  final bool isHeroFlies;
  final String? whoFlies;
  final List<Product>? filterdProductList;
  final List<Product>? products;
  final List<Product>? productsToShow;
  final Map<String, CarouselVisibleRange> visibleCarouselRanges;
  final StorePageLayout layout;

  const StorePageState({
    this.filterdProductList,
    this.products,
    this.productsToShow,
    this.visibleCarouselRanges = const {},
    this.isHeroFlies = false,
    this.whoFlies,
    required this.layout,
  });

  /// Builds the state with every derived layout value from [layout].
  factory StorePageState.fromLayout(AppLayoutState layout) => StorePageState(
    layout: StorePageLayout.fromAppLayout(layout),
  );

  StorePageState copyWith({
    List<Product>? filterdProductList,
    List<Product>? products,
    List<Product>? productsToShow,
    Map<String, CarouselVisibleRange>? visibleCarouselRanges,
    bool? isHeroFlies,
    String? whoFlies,
    StorePageLayout? layout,
  }) {
    return StorePageState(
      filterdProductList: filterdProductList ?? this.filterdProductList,
      products: products ?? this.products,
      productsToShow: productsToShow ?? this.productsToShow,
      visibleCarouselRanges: visibleCarouselRanges ?? this.visibleCarouselRanges,
      isHeroFlies: isHeroFlies ?? this.isHeroFlies,
      whoFlies: whoFlies == null
          ? this.whoFlies
          : whoFlies.isEmpty
          ? null
          : whoFlies,
      layout: layout ?? this.layout,
    );
  }

  @override
  List<Object?> get props => [
    filterdProductList,
    products,
    productsToShow,
    visibleCarouselRanges,
    isHeroFlies,
    whoFlies,
    layout,
  ];
}

class StorePageCubit extends Cubit<StorePageState> {
  /// Category tags rendered as carousels, in page order.
  static const List<String> categoryTags = ['Mobile Game', 'Service'];

  final DatabaseBloc _dbBloc;
  final AppLayoutCubit _appLayoutCubit;
  late final StreamSubscription _dbSubscription;
  late final StreamSubscription _layoutSubscription;

  /// Latest scroll metrics reported per category carousel.
  final Map<String, ({double offset, double viewportWidth})> _carouselMetrics = {};

  StorePageCubit({required DatabaseBloc dbBLoc, required AppLayoutCubit layoutCubit})
    : _dbBloc = dbBLoc,
      _appLayoutCubit = layoutCubit,
      super(StorePageState.fromLayout(layoutCubit.state)) {
    final prdtcs = dbBLoc.state.products;
    final initial = state.copyWith(products: prdtcs, productsToShow: prdtcs);
    emit(
      initial.copyWith(
        visibleCarouselRanges: _computeVisibleRanges(layout: initial.layout, products: prdtcs),
      ),
    );
    _dbSubscription = _dbBloc.stream.listen((dbState) {
      if (dbState.states == DatabaseStates.productsFetched) {
        final next = state.copyWith(
          products: dbState.products,
          productsToShow: (state.filterdProductList?.isEmpty ?? true) ? dbState.products : state.filterdProductList,
        );
        emit(
          next.copyWith(
            visibleCarouselRanges: _computeVisibleRanges(layout: next.layout, products: next.products),
          ),
        );
      }
    });
    _layoutSubscription = _appLayoutCubit.stream.listen(
      (layoutState) => _syncLayout(layoutState),
    );
  }

  void _syncLayout(AppLayoutState layout) {
    final nextLayout = StorePageLayout.fromAppLayout(layout);
    // A resize changes the carousel viewport; refresh the cached width so the
    // next range computation is not stuck on the previous size.
    for (final entry in _carouselMetrics.entries.toList(growable: false)) {
      _carouselMetrics[entry.key] = (
        offset: entry.value.offset,
        viewportWidth: nextLayout.categoryCarouselViewportWidth,
      );
    }
    final next = state.copyWith(layout: nextLayout);
    emit(
      next.copyWith(
        visibleCarouselRanges: _computeVisibleRanges(layout: nextLayout, products: next.products),
      ),
    );
  }

  /// Called by the view whenever a category carousel reports new scroll metrics.
  ///
  /// Only emits when the fully visible card range actually changes, so regular
  /// scrolling does not rebuild the page.
  void updateCategoryCarouselMetrics({
    required String categoryTag,
    required double scrollOffset,
    required double viewportWidth,
  }) {
    _carouselMetrics[categoryTag] = (offset: scrollOffset, viewportWidth: viewportWidth);
    final nextRange = _visibleRangeFor(
      categoryTag: categoryTag,
      layout: state.layout,
      products: state.products,
      metrics: _carouselMetrics[categoryTag],
    );
    if (state.visibleCarouselRanges[categoryTag] == nextRange) return;
    emit(
      state.copyWith(
        visibleCarouselRanges: {...state.visibleCarouselRanges, categoryTag: nextRange},
      ),
    );
  }

  Map<String, CarouselVisibleRange> _computeVisibleRanges({
    required StorePageLayout layout,
    required List<Product>? products,
  }) {
    return {
      for (final tag in categoryTags)
        tag: _visibleRangeFor(
          categoryTag: tag,
          layout: layout,
          products: products,
          metrics: _carouselMetrics[tag],
        ),
    };
  }

  CarouselVisibleRange _visibleRangeFor({
    required String categoryTag,
    required StorePageLayout layout,
    required List<Product>? products,
    required ({double offset, double viewportWidth})? metrics,
  }) {
    final int itemCount = (products ?? const <Product>[]).where((product) => product.category == categoryTag).length;
    return computeFullyVisibleCarouselRange(
      scrollOffset: metrics?.offset ?? 0.0,
      viewportWidth: metrics?.viewportWidth ?? layout.categoryCarouselViewportWidth,
      cardWidth: layout.categoryProductWidth,
      cardMargin: layout.categoryProductMargin,
      itemCount: itemCount,
    );
  }

  void setFilteredList(List<Product> filteredList) {
    if (filteredList.isEmpty) {
      emit(state.copyWith(productsToShow: state.products));
    } else {
      emit(state.copyWith(productsToShow: filteredList));
    }
  }

  void setHeroFlightTrue(String whoFlies) {
    emit(state.copyWith(isHeroFlies: true, whoFlies: whoFlies));
  }

  void setHeroFlightFalse() {
    emit(state.copyWith(isHeroFlies: false, whoFlies: ''));
  }

  @override
  Future<void> close() {
    _dbSubscription.cancel();
    _layoutSubscription.cancel();
    return super.close();
  }
}
