import 'dart:async';
import 'dart:math' as math;

import 'package:crabpay/core/backend/chat_service/chat_inner_circle/chat_bloc/chat_bloc.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/chat_bloc/chat_state.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/cart_bloc/cart_bloc.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/cart_bloc/cart_bloc_state.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/cart_item_model.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/crab_order_model.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

/// Every layout value the orders view needs, derived once per layout sync.
@immutable
class OrdersViewLayout extends Equatable {
  /// Capped content width, so wide web viewports never stretch the page.
  final double width;

  /// Horizontal page margin around the order lists.
  final EdgeInsets pageHorizontalPadding;

  /// Bottom padding of the order lists, covering the system safe area.
  final double listBottomPadding;

  /// Minimum width and height of interactive elements.
  final double minTapTargetSize;

  /// Height the [Scaffold] should reserve for the custom app bar.
  final double appBarPreferredHeight;

  /// Height of the gradient scrim behind the app bar.
  final double appBarScrimHeight;

  /// Padding of the app bar row, including the safe area at the top.
  final EdgeInsets appBarPadding;

  /// Width and height of the app bar back and search buttons.
  final double appBarButtonSize;

  /// Corner radius of the app bar buttons.
  final double appBarCornerRadius;

  /// Corner radius of the app bar highlight borders, concentric with
  /// [appBarCornerRadius].
  final double appBarBorderCornerRadius;

  /// Horizontal gap between the app bar items.
  final double appBarItemSpacing;

  /// Horizontal padding of the app bar title container.
  final EdgeInsets appBarTitlePadding;

  /// Font size of the app bar title.
  final double appBarTitleFontSize;

  /// Size of the app bar icons.
  final double appBarIconSize;

  /// Distance from the top screen edge to the page bar and the search bar.
  final double secondaryBarTopOffset;

  /// Horizontal padding around the page bar and the search bar.
  final EdgeInsets secondaryBarHorizontalPadding;

  /// Height of the page bar, always a valid tap target.
  final double pageBarHeight;

  /// Corner radius of the page bar.
  final double pageBarCornerRadius;

  /// Corner radius of the page bar highlight border.
  final double pageBarBorderCornerRadius;

  /// Corner radius of the sliding tab indicator.
  final double pageBarIndicatorCornerRadius;

  /// Horizontal inset of the sliding tab indicator inside its tab.
  final double pageBarIndicatorHorizontalInset;

  /// Vertical inset of the sliding tab indicator inside its tab.
  final double pageBarIndicatorVerticalInset;

  /// Font size of the page bar tab labels.
  final double pageBarFontSize;

  /// Top padding of the delivery lists, so content clears both bars.
  final double deliveryListTopPadding;

  /// Minimum height of the search bar, so larger text scales still fit.
  final double searchBarMinHeight;

  /// Corner radius of the search bar.
  final double searchBarCornerRadius;

  /// Inner padding of the search bar.
  final EdgeInsets searchBarPadding;

  /// Vertical gap between the search bar texts.
  final double searchBarSpacing;

  /// Font size of the search bar title.
  final double searchBarTitleFontSize;

  /// Font size of the search bar date labels.
  final double searchBarDateFontSize;

  /// Top padding of the searched list, so content clears both bars.
  final double searchedListTopPadding;

  /// Vertical gap above every order card.
  final double cardTopSpacing;

  /// Corner radius of the order cards.
  final double cardCornerRadius;

  /// Corner radius of the card header and stats rows.
  final double cardInnerCornerRadius;

  /// Padding inside the order cards.
  final EdgeInsets cardInnerPadding;

  /// Vertical gap between card sections.
  final double cardSectionSpacing;

  /// Bottom margin of the card header row.
  final double cardHeaderBottomMargin;

  /// Padding of the card header row.
  final EdgeInsets cardHeaderPadding;

  /// Padding of the card stats row.
  final EdgeInsets cardStatsPadding;

  /// Horizontal margin of the card image row.
  final double cardImagesHorizontalMargin;

  /// Width and height of the card product thumbnails.
  final double cardThumbnailSize;

  /// Corner radius of the card product thumbnails.
  final double cardThumbnailCornerRadius;

  /// Gap between the card product thumbnails.
  final double cardImageSpacing;

  /// Height of the "+N" badge in the card image row.
  final double cardMoreBadgeHeight;

  /// Width of the "+N" badge in the card image row.
  final double cardMoreBadgeWidth;

  /// Corner radius of the "+N" badge.
  final double cardMoreBadgeCornerRadius;

  /// Font size of the "+N" badge.
  final double cardMoreBadgeFontSize;

  /// Size of the card support icons.
  final double cardIconSize;

  /// Font size of card titles such as the order date.
  final double cardTitleFontSize;

  /// Font size of secondary card text.
  final double cardMetaFontSize;

  /// Font size of the card stat values.
  final double cardStatValueFontSize;

  /// Padding of the load more section, covering the bottom safe area.
  final EdgeInsets loadMoreSectionPadding;

  /// Font size of body text such as load more buttons.
  final double bodyFontSize;

  /// Maximum width of the order details dialog.
  final double dialogWidth;

  /// Maximum height of the order details dialog.
  final double dialogMaxHeight;

  /// Padding between the order details dialog and the screen edges.
  final EdgeInsets dialogInsetPadding;

  /// Corner radius of the order details dialog.
  final double dialogCornerRadius;

  /// Corner radius of the surfaces nested inside the dialog.
  final double dialogInnerCornerRadius;

  /// Margin between the dialog surface and its content.
  final EdgeInsets dialogOuterMargin;

  /// Width of the hairline border framing the order details dialog.
  final double dialogBorderWidth;

  /// Padding inside the order details dialog, around the header and the list.
  final EdgeInsets dialogContentPadding;

  /// Corner radius of the outlined support buttons in the dialog.
  final double dialogSupportCornerRadius;

  /// Padding inside the outlined support buttons in the dialog.
  final EdgeInsets dialogSupportButtonPadding;

  /// Spacing between the metadata chips of a dialog item row.
  final double dialogChipSpacing;

  /// Vertical gap between the dialog sections.
  final double dialogSectionSpacing;

  /// Padding of the scrollable list inside the dialog.
  final EdgeInsets dialogListPadding;

  /// Bottom gap between the dialog list rows.
  final double dialogItemSpacing;

  /// Top margin of the dialog row thumbnails.
  final EdgeInsets dialogItemImageMargin;

  /// Padding of the dialog row text column.
  final EdgeInsets dialogItemContentPadding;

  /// Corner radius of the dialog row thumbnails.
  final double dialogItemImageCornerRadius;

  /// Corner radius of the purchase details chip.
  final double detailsChipCornerRadius;

  /// Padding of the purchase details chip.
  final EdgeInsets detailsChipPadding;

  /// Font size of the purchase details chip.
  final double detailsChipFontSize;

  /// Font size of the price rows.
  final double priceFontSize;

  /// Maximum width of the date range picker dialog.
  final double datePickerDialogWidth;

  /// Height reserved for the date range picker grid.
  final double datePickerHeight;

  /// Font size of the date range picker header.
  final double datePickerHeaderFontSize;

  const OrdersViewLayout({
    required this.width,
    required this.pageHorizontalPadding,
    required this.listBottomPadding,
    required this.minTapTargetSize,
    required this.appBarPreferredHeight,
    required this.appBarScrimHeight,
    required this.appBarPadding,
    required this.appBarButtonSize,
    required this.appBarCornerRadius,
    required this.appBarBorderCornerRadius,
    required this.appBarItemSpacing,
    required this.appBarTitlePadding,
    required this.appBarTitleFontSize,
    required this.appBarIconSize,
    required this.secondaryBarTopOffset,
    required this.secondaryBarHorizontalPadding,
    required this.pageBarHeight,
    required this.pageBarCornerRadius,
    required this.pageBarBorderCornerRadius,
    required this.pageBarIndicatorCornerRadius,
    required this.pageBarIndicatorHorizontalInset,
    required this.pageBarIndicatorVerticalInset,
    required this.pageBarFontSize,
    required this.deliveryListTopPadding,
    required this.searchBarMinHeight,
    required this.searchBarCornerRadius,
    required this.searchBarPadding,
    required this.searchBarSpacing,
    required this.searchBarTitleFontSize,
    required this.searchBarDateFontSize,
    required this.searchedListTopPadding,
    required this.cardTopSpacing,
    required this.cardCornerRadius,
    required this.cardInnerCornerRadius,
    required this.cardInnerPadding,
    required this.cardSectionSpacing,
    required this.cardHeaderBottomMargin,
    required this.cardHeaderPadding,
    required this.cardStatsPadding,
    required this.cardImagesHorizontalMargin,
    required this.cardThumbnailSize,
    required this.cardThumbnailCornerRadius,
    required this.cardImageSpacing,
    required this.cardMoreBadgeHeight,
    required this.cardMoreBadgeWidth,
    required this.cardMoreBadgeCornerRadius,
    required this.cardMoreBadgeFontSize,
    required this.cardIconSize,
    required this.cardTitleFontSize,
    required this.cardMetaFontSize,
    required this.cardStatValueFontSize,
    required this.loadMoreSectionPadding,
    required this.bodyFontSize,
    required this.dialogWidth,
    required this.dialogMaxHeight,
    required this.dialogInsetPadding,
    required this.dialogCornerRadius,
    required this.dialogInnerCornerRadius,
    required this.dialogOuterMargin,
    required this.dialogBorderWidth,
    required this.dialogContentPadding,
    required this.dialogSupportCornerRadius,
    required this.dialogSupportButtonPadding,
    required this.dialogChipSpacing,
    required this.dialogSectionSpacing,
    required this.dialogListPadding,
    required this.dialogItemSpacing,
    required this.dialogItemImageMargin,
    required this.dialogItemContentPadding,
    required this.dialogItemImageCornerRadius,
    required this.detailsChipCornerRadius,
    required this.detailsChipPadding,
    required this.detailsChipFontSize,
    required this.priceFontSize,
    required this.datePickerDialogWidth,
    required this.datePickerHeight,
    required this.datePickerHeaderFontSize,
  });

  factory OrdersViewLayout.fromAppLayout(AppLayoutState layout) {
    final double width = math.max(0.0, layout.width);
    final double topPadding = math.max(0.0, layout.topPadding);
    final double bottomPadding = math.max(0.0, layout.bottomPadding);
    final double padding = math.max(0.0, layout.standardPadding);
    final double screenEdgePadding = math.max(0.0, layout.screenEdgePadding);
    final double cornerRadius = math.max(0.0, layout.cornerRadius);
    final double appBarHeight = math.max(0.0, layout.appBarHeight);
    final double appBarTopPadding = math.max(0.0, layout.appBarTopPadding);
    final double minTapTarget = 48.0;

    final double appBarButtonSize = math.max(minTapTarget, appBarHeight);
    final double appBarCornerRadius = appBarButtonSize / 2;
    final double secondaryBarTopOffset = appBarTopPadding + appBarButtonSize + padding;
    final double pageBarHeight = math.max(minTapTarget, appBarHeight * 0.85);
    final double searchBarMinHeight = math.max(64.0, appBarHeight * 1.2);
    final double pageBarCornerRadius = cornerRadius * 0.7;

    return OrdersViewLayout(
      width: width,
      pageHorizontalPadding: EdgeInsets.symmetric(horizontal: screenEdgePadding),
      listBottomPadding: bottomPadding + screenEdgePadding,
      minTapTargetSize: minTapTarget,
      appBarPreferredHeight: math.max(0.0, appBarTopPadding + appBarButtonSize - topPadding),
      appBarScrimHeight: appBarTopPadding + appBarButtonSize * 0.6,
      appBarPadding: EdgeInsets.only(top: appBarTopPadding, left: padding, right: padding),
      appBarButtonSize: appBarButtonSize,
      appBarCornerRadius: appBarCornerRadius,
      appBarBorderCornerRadius: appBarCornerRadius - padding / 4,
      appBarItemSpacing: padding / 2,
      appBarTitlePadding: EdgeInsets.symmetric(horizontal: padding * 2),
      appBarTitleFontSize: layout.largeFontSize.clamp(18.0, 26.0).toDouble(),
      appBarIconSize: (appBarHeight * 0.55).clamp(20.0, 28.0).toDouble(),
      secondaryBarTopOffset: secondaryBarTopOffset,
      secondaryBarHorizontalPadding: EdgeInsets.symmetric(horizontal: padding),
      pageBarHeight: pageBarHeight,
      pageBarCornerRadius: pageBarCornerRadius,
      pageBarBorderCornerRadius: pageBarCornerRadius * 1.1,
      pageBarIndicatorCornerRadius: pageBarCornerRadius * 1.15,
      pageBarIndicatorHorizontalInset: padding / 2,
      pageBarIndicatorVerticalInset: padding / 4,
      pageBarFontSize: layout.mediumFontSize,
      deliveryListTopPadding: secondaryBarTopOffset + pageBarHeight + padding,
      searchBarMinHeight: searchBarMinHeight,
      searchBarCornerRadius: pageBarCornerRadius,
      searchBarPadding: EdgeInsets.all(padding / 2),
      searchBarSpacing: padding / 2,
      searchBarTitleFontSize: layout.mediumFontSize,
      searchBarDateFontSize: layout.smallFontSize,
      searchedListTopPadding: secondaryBarTopOffset + searchBarMinHeight + padding,
      cardTopSpacing: padding * 2,
      cardCornerRadius: cornerRadius,
      cardInnerCornerRadius: layout.innerCornerRadius(padding / 2),
      cardInnerPadding: EdgeInsets.all(padding / 2),
      cardSectionSpacing: padding,
      cardHeaderBottomMargin: padding,
      cardHeaderPadding: EdgeInsets.symmetric(horizontal: padding * 2, vertical: padding / 2),
      cardStatsPadding: EdgeInsets.symmetric(horizontal: padding * 2, vertical: padding / 2),
      cardImagesHorizontalMargin: padding,
      cardThumbnailSize: width * 0.1,
      cardThumbnailCornerRadius: padding / 2,
      cardImageSpacing: padding / 4,
      cardMoreBadgeHeight: width * 0.075,
      cardMoreBadgeWidth: width * 0.1,
      cardMoreBadgeCornerRadius: layout.innerCornerRadius(padding / 2),
      cardMoreBadgeFontSize: layout.smallFontSize,
      cardIconSize: (appBarHeight * 0.5).clamp(20.0, 28.0).toDouble(),
      cardTitleFontSize: layout.mediumFontSize,
      cardMetaFontSize: layout.smallFontSize,
      cardStatValueFontSize: layout.mediumFontSize,
      loadMoreSectionPadding: EdgeInsets.fromLTRB(
        screenEdgePadding * 4,
        padding / 2,
        screenEdgePadding * 4,
        bottomPadding + screenEdgePadding,
      ),
      bodyFontSize: layout.mediumFontSize,
      dialogWidth: width,
      dialogMaxHeight: width * 0.92,
      dialogInsetPadding: EdgeInsets.symmetric(horizontal: screenEdgePadding, vertical: screenEdgePadding),
      dialogCornerRadius: cornerRadius,
      dialogInnerCornerRadius: layout.innerCornerRadius(padding / 2),
      dialogOuterMargin: EdgeInsets.all(padding / 2),
      dialogBorderWidth: 1.0,
      dialogContentPadding: EdgeInsets.all(padding),
      dialogSupportCornerRadius: layout.innerCornerRadius(padding),
      dialogSupportButtonPadding: EdgeInsets.symmetric(horizontal: padding, vertical: padding / 4),
      dialogChipSpacing: padding / 4,
      dialogSectionSpacing: padding / 2,
      dialogListPadding: EdgeInsets.all(padding * 1.5),
      dialogItemSpacing: padding / 2,
      dialogItemImageMargin: EdgeInsets.only(top: padding),
      dialogItemContentPadding: EdgeInsets.symmetric(horizontal: padding * 2, vertical: padding / 2),
      dialogItemImageCornerRadius: padding,
      detailsChipCornerRadius: padding * 1.25,
      detailsChipPadding: EdgeInsets.all(padding / 2),
      detailsChipFontSize: layout.smallFontSize,
      priceFontSize: layout.mediumFontSize,
      datePickerDialogWidth: width,
      datePickerHeight: width * 0.92,
      datePickerHeaderFontSize: layout.bigFontSize,
    );
  }

  @override
  List<Object?> get props => [
    width,
    pageHorizontalPadding,
    listBottomPadding,
    minTapTargetSize,
    appBarPreferredHeight,
    appBarScrimHeight,
    appBarPadding,
    appBarButtonSize,
    appBarCornerRadius,
    appBarBorderCornerRadius,
    appBarItemSpacing,
    appBarTitlePadding,
    appBarTitleFontSize,
    appBarIconSize,
    secondaryBarTopOffset,
    secondaryBarHorizontalPadding,
    pageBarHeight,
    pageBarCornerRadius,
    pageBarBorderCornerRadius,
    pageBarIndicatorCornerRadius,
    pageBarIndicatorHorizontalInset,
    pageBarIndicatorVerticalInset,
    pageBarFontSize,
    deliveryListTopPadding,
    searchBarMinHeight,
    searchBarCornerRadius,
    searchBarPadding,
    searchBarSpacing,
    searchBarTitleFontSize,
    searchBarDateFontSize,
    searchedListTopPadding,
    cardTopSpacing,
    cardCornerRadius,
    cardInnerCornerRadius,
    cardInnerPadding,
    cardSectionSpacing,
    cardHeaderBottomMargin,
    cardHeaderPadding,
    cardStatsPadding,
    cardImagesHorizontalMargin,
    cardThumbnailSize,
    cardThumbnailCornerRadius,
    cardImageSpacing,
    cardMoreBadgeHeight,
    cardMoreBadgeWidth,
    cardMoreBadgeCornerRadius,
    cardMoreBadgeFontSize,
    cardIconSize,
    cardTitleFontSize,
    cardMetaFontSize,
    cardStatValueFontSize,
    loadMoreSectionPadding,
    bodyFontSize,
    dialogWidth,
    dialogMaxHeight,
    dialogInsetPadding,
    dialogCornerRadius,
    dialogInnerCornerRadius,
    dialogOuterMargin,
    dialogBorderWidth,
    dialogContentPadding,
    dialogSupportCornerRadius,
    dialogSupportButtonPadding,
    dialogChipSpacing,
    dialogSectionSpacing,
    dialogListPadding,
    dialogItemSpacing,
    dialogItemImageMargin,
    dialogItemContentPadding,
    dialogItemImageCornerRadius,
    detailsChipCornerRadius,
    detailsChipPadding,
    detailsChipFontSize,
    priceFontSize,
    datePickerDialogWidth,
    datePickerHeight,
    datePickerHeaderFontSize,
  ];
}

class OrdersViewState extends Equatable {
  final OrdersViewLayout layout;
  final int page;
  final bool isSyncingPages;
  final bool isLoadingMore;
  final bool hasMoreNotDeliveredOrders;
  final bool hasMoreDeliveredOrders;
  final bool hasMoreSearchedOrders;
  final List<CrabOrder>? crabNotDeliveredOrders;
  final List<CrabOrder>? crabDeliveredOrders;
  final List<CrabOrder>? crabSearchedOrders;
  final bool isSerchOpen;
  final DateTime? fromDate;
  final DateTime? toDate;
  final bool isSupportMessageSending;

  const OrdersViewState({
    required this.layout,
    this.isLoadingMore = false,
    this.hasMoreNotDeliveredOrders = true,
    this.crabNotDeliveredOrders,
    this.page = 0,
    this.hasMoreDeliveredOrders = true,
    this.crabDeliveredOrders,
    this.isSyncingPages = false,
    this.isSerchOpen = false,
    this.hasMoreSearchedOrders = true,
    this.crabSearchedOrders,
    this.fromDate,
    this.toDate,
    this.isSupportMessageSending = false,
  });

  /// Builds the state with every derived layout value from [layout].
  factory OrdersViewState.fromLayout(AppLayoutState layout) {
    return OrdersViewState(layout: OrdersViewLayout.fromAppLayout(layout));
  }

  OrdersViewState copyWith({
    OrdersViewLayout? layout,
    int? page,
    bool? isLoadingMore,
    bool? hasMoreNotDeliveredOrders,
    List<CrabOrder>? crabNotDeliveredOrders,
    bool? hasMoreDeliveredOrders,
    List<CrabOrder>? crabDeliveredOrders,
    bool? isSyncingPages,
    bool? isSerchOpen,
    bool? hasMoreSearchedOrders,
    List<CrabOrder>? crabSearchedOrders,
    DateTime? fromDate,
    DateTime? toDate,
    bool? isSupportMessageSending,
  }) {
    return OrdersViewState(
      layout: layout ?? this.layout,
      page: page ?? this.page,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMoreNotDeliveredOrders: hasMoreNotDeliveredOrders ?? this.hasMoreNotDeliveredOrders,
      crabNotDeliveredOrders: crabNotDeliveredOrders ?? this.crabNotDeliveredOrders,
      crabDeliveredOrders: crabDeliveredOrders ?? this.crabDeliveredOrders,
      hasMoreDeliveredOrders: hasMoreDeliveredOrders ?? this.hasMoreDeliveredOrders,
      isSyncingPages: isSyncingPages ?? this.isSyncingPages,
      isSerchOpen: isSerchOpen ?? this.isSerchOpen,
      hasMoreSearchedOrders: hasMoreSearchedOrders ?? this.hasMoreSearchedOrders,
      crabSearchedOrders: crabSearchedOrders ?? this.crabSearchedOrders,
      fromDate: fromDate == null
          ? this.fromDate
          : fromDate == DateTime(0)
          ? null
          : fromDate,
      toDate: toDate == null
          ? this.toDate
          : toDate == DateTime(0)
          ? null
          : toDate,
      isSupportMessageSending: isSupportMessageSending ?? this.isSupportMessageSending,
    );
  }

  @override
  List<Object?> get props => [
    layout,
    isLoadingMore,
    hasMoreNotDeliveredOrders,
    crabNotDeliveredOrders,
    page,
    hasMoreDeliveredOrders,
    crabDeliveredOrders,
    isSyncingPages,
    isSerchOpen,
    hasMoreSearchedOrders,
    crabSearchedOrders,
    fromDate,
    toDate,
    isSupportMessageSending,
  ];
}

class OrdersViewCubit extends Cubit<OrdersViewState> {
  final AppLayoutCubit _appLayoutCubit;
  final CartBloc _cartBloc;
  final ChatBloc _chatBloc;
  final List<Product> _products;
  late final StreamSubscription _layoutSubscription;
  late final StreamSubscription _cartSubscription;
  late final StreamSubscription _chatSubscription;
  OrdersViewCubit({
    required AppLayoutCubit layoutCubit,
    required CartBloc cartBloc,
    required ChatBloc chatBloc,
    required List<Product> products,
  }) : _appLayoutCubit = layoutCubit,
       _products = products,
       _cartBloc = cartBloc,
       _chatBloc = chatBloc,
       super(OrdersViewState.fromLayout(layoutCubit.state)) {
    _layoutSubscription = _appLayoutCubit.stream.listen(
      (layoutState) => _syncLayout(layoutState),
    );
    _syncDataForNotDeliveredOrders(_cartBloc.state);
    _cartSubscription = _cartBloc.stream.listen((cartState) {
      if (cartState.states == CartStates.loadedMoreOrdersNotDeliveredOrders) {
        _syncDataForNotDeliveredOrders(cartState);
      }
      if (cartState.states == CartStates.loadedMoreOrdersDeliveredOrders) {
        _syncDataForDeliveredOrders(cartState);
      }
      if (cartState.states == CartStates.searchedOrders) {
        _syncSearchedOrders(cartState);
      }
    });
    _chatSubscription = _chatBloc.stream.listen((chatState) {
      if (chatState.status == ChatStates.shadowMessageSent) {
        Fluttertoast.showToast(msg: 'sent');
        emit(state.copyWith(isSupportMessageSending: false));
      } else if (chatState.status == ChatStates.shadowMessageSentFailed) {
        Fluttertoast.showToast(msg: 'failed');
        emit(state.copyWith(isSupportMessageSending: false));
      }
    });
  }

  void _syncLayout(AppLayoutState layout) => emit(
    state.copyWith(layout: OrdersViewLayout.fromAppLayout(layout)),
  );

  void _syncDataForNotDeliveredOrders(CartState cartState) {
    _setHasMoreNotDeliveredOrders(
      cartState.notDeliveredOrders?.hasMore ?? false,
    );
    _setNotDeliveredOrderGroups(
      crabNotDeliveredOrders: cartState.itemsOfNotDeliveredOrders ?? {},
    );
    setLoadingState(false);
  }

  void _setHasMoreNotDeliveredOrders(bool hasMoreNotDeliveredOrders) {
    emit(state.copyWith(hasMoreNotDeliveredOrders: hasMoreNotDeliveredOrders));
  }

  void _setNotDeliveredOrderGroups({
    required Map<String, List<CartItem>> crabNotDeliveredOrders,
  }) {
    List<CrabOrder> result = [];
    for (var orderEntry in crabNotDeliveredOrders.entries) {
      result.add(
        CrabOrder.fromOrderEntry(orderEntry: orderEntry, products: _products),
      );
    }
    emit(state.copyWith(crabNotDeliveredOrders: result));
  }

  void _syncDataForDeliveredOrders(CartState cartState) {
    _setHasMoreDeliveredOrders(cartState.deliveredOrders?.hasMore ?? false);
    _setDeliveredOrderGroups(
      crabDeliveredOrders: cartState.itemsOfDeliveredOrders ?? {},
    );
    setLoadingState(false);
  }

  void _setHasMoreDeliveredOrders(bool hasMoreDeliveredOrders) {
    emit(state.copyWith(hasMoreDeliveredOrders: hasMoreDeliveredOrders));
  }

  void _setDeliveredOrderGroups({
    required Map<String, List<CartItem>> crabDeliveredOrders,
  }) {
    List<CrabOrder> result = [];
    for (var orderEntry in crabDeliveredOrders.entries) {
      result.add(
        CrabOrder.fromOrderEntry(orderEntry: orderEntry, products: _products),
      );
    }
    emit(state.copyWith(crabDeliveredOrders: result));
  }

  void _syncSearchedOrders(CartState cartState) {
    _setHasMoreSearchedOrders(cartState.searchedOrders?.hasMore ?? true);
    _setSearchedOrderGroups(
      crabSearchedOrders: cartState.itemsOfSearchedOrders ?? {},
    );
    setLoadingState(false);
  }

  void _setHasMoreSearchedOrders(bool hasMoreSearchedOrders) {
    emit(state.copyWith(hasMoreSearchedOrders: hasMoreSearchedOrders));
  }

  void _setSearchedOrderGroups({
    required Map<String, List<CartItem>> crabSearchedOrders,
  }) {
    List<CrabOrder> result = [];
    for (var orderEntry in crabSearchedOrders.entries) {
      result.add(
        CrabOrder.fromOrderEntry(orderEntry: orderEntry, products: _products),
      );
    }
    emit(state.copyWith(crabSearchedOrders: result));
  }

  void setSearchingState(bool isSerchOpen) {
    emit(state.copyWith(isSerchOpen: isSerchOpen));
    setSearchFilterParameters(null, null);
  }

  void setSearchFilterParameters(DateTime? fromDate, DateTime? toDate) {
    emit(
      state.copyWith(
        fromDate: fromDate ?? DateTime(0),
        toDate: toDate ?? DateTime(0),
      ),
    );
  }

  void setSyncingState(bool isSyncingPages) {
    emit(state.copyWith(isSyncingPages: isSyncingPages));
  }

  void setLoadingState(bool isLoading) {
    emit(state.copyWith(isLoadingMore: isLoading));
  }

  void setPage(int index) {
    emit(state.copyWith(page: index));
  }

  void setSupportMessageStateTrue() {
    emit(state.copyWith(isSupportMessageSending: true));
  }

  @override
  Future<void> close() {
    _layoutSubscription.cancel();
    _cartSubscription.cancel();
    _chatSubscription.cancel();
    return super.close();
  }
}
