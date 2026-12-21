import 'dart:async';
import 'dart:math' as math;

import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_fields_model.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_state.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/cart_bloc/cart_bloc.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/cart_bloc/cart_bloc_state.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/driver/product_layer_geometry.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crabpay/core/app_services/app_toast.dart';

export 'package:crabpay/views/main_screen/_sub/product_view/driver/product_layer_geometry.dart'
    show LayerSnapResult, LayerStop, ProductLayerGeometry, ProductViewLayers;

/// Every layout value the product view needs, derived once per layout sync so
/// the views can render them without any arithmetic.
@immutable
class ProductViewLayout extends Equatable {
  /// Capped page width, so wide web viewports are letterboxed.
  final double pageWidth;

  /// Platform safe area at the top of the screen.
  final double topPadding;

  /// Platform safe area at the bottom of the screen.
  final double bottomPadding;

  /// Inner content padding.
  final double padding;

  /// Page margin between the screen edge and the content.
  final double screenEdgePadding;

  /// Base corner radius.
  final double cornerRadius;

  /// Height of the in-app top bar, derived from the capped width.
  final double appBarHeight;

  final double titleFontSize;
  final double sectionHeaderFontSize;
  final double buttonFontSize;

  /// Body text size used by markdown/latex content in the description sheet.
  final double bodyFontSize;

  /// Minimum size of tappable buttons, never below 48x48.
  final double tapTargetSize;

  /// Size of the icons inside the app bar buttons.
  final double appBarIconSize;

  /// Size of the shopping cart icon inside the buy button row.
  final double cartIconSize;

  /// Corner radius of the description and buy sheets.
  final double sheetTopRadius;

  /// Corner radius of the pill-shaped buttons and the price display.
  final double pillRadius;

  /// Height of the highlight border drawn over the sheet handle area.
  final double gradientBarHeight;
  final double gradientBarRadius;
  final double gradientBorderWidth;

  /// Thickness of the vertical divider inside the cart counter pill.
  final double dividerWidth;

  /// Size of the floating price display pill.
  final double priceDisplayWidth;
  final double priceDisplayHeight;

  /// Size of the placeholder shown while product fields load.
  final double shimmerHeight;
  final double shimmerRadius;

  /// Height of the buy button row, tap-target safe.
  final double buttonRowHeight;

  /// Extra scroll space below the fields so content clears the button row.
  final double fieldsBottomSpacer;

  /// Overlap between the hero image and the description sheet.
  final double heroBottomInset;

  /// Subtle pill handle dimensions at the top of each draggable sheet.
  final double dragHandleWidth;
  final double dragHandleHeight;
  final double dragHandleVerticalPadding;

  final EdgeInsets descriptionPadding;
  final EdgeInsets descriptionHeaderPadding;
  final EdgeInsets fieldsPadding;
  final EdgeInsets buttonRowPadding;
  final EdgeInsets costDisplayPadding;

  const ProductViewLayout({
    required this.pageWidth,
    required this.topPadding,
    required this.bottomPadding,
    required this.padding,
    required this.screenEdgePadding,
    required this.cornerRadius,
    required this.appBarHeight,
    required this.titleFontSize,
    required this.sectionHeaderFontSize,
    required this.buttonFontSize,
    required this.bodyFontSize,
    required this.tapTargetSize,
    required this.appBarIconSize,
    required this.cartIconSize,
    required this.sheetTopRadius,
    required this.pillRadius,
    required this.gradientBarHeight,
    required this.gradientBarRadius,
    required this.gradientBorderWidth,
    required this.dividerWidth,
    required this.priceDisplayWidth,
    required this.priceDisplayHeight,
    required this.shimmerHeight,
    required this.shimmerRadius,
    required this.buttonRowHeight,
    required this.fieldsBottomSpacer,
    required this.heroBottomInset,
    required this.dragHandleWidth,
    required this.dragHandleHeight,
    required this.dragHandleVerticalPadding,
    required this.descriptionPadding,
    required this.descriptionHeaderPadding,
    required this.fieldsPadding,
    required this.buttonRowPadding,
    required this.costDisplayPadding,
  });

  factory ProductViewLayout.fromAppLayout(AppLayoutState layout) {
    final double pageWidth = math.max(0.0, layout.width);
    final double topPadding = math.max(0.0, layout.topPadding);
    final double bottomPadding = math.max(0.0, layout.bottomPadding);
    final double padding = math.max(0.0, layout.standardPadding);
    final double screenEdgePadding = math.max(0.0, layout.screenEdgePadding);
    final double cornerRadius = math.max(0.0, layout.cornerRadius);
    final double appBarHeight = math.max(0.0, layout.appBarHeight);
    final double tapTargetSize = math.max(48.0, appBarHeight);
    final double pillRadius = cornerRadius * 1.5;
    final double priceDisplayWidth = pageWidth * 0.256;
    final double buttonRowHeight = tapTargetSize + padding;

    return ProductViewLayout(
      pageWidth: pageWidth,
      topPadding: topPadding,
      bottomPadding: bottomPadding,
      padding: padding,
      screenEdgePadding: screenEdgePadding,
      cornerRadius: cornerRadius,
      appBarHeight: appBarHeight,
      titleFontSize: layout.largeFontSize,
      sectionHeaderFontSize: layout.bigFontSize,
      buttonFontSize: layout.mediumFontSize,
      bodyFontSize: layout.mediumFontSize,
      tapTargetSize: tapTargetSize,
      appBarIconSize: appBarHeight * 2 / 3,
      cartIconSize: appBarHeight * 0.625,
      sheetTopRadius: cornerRadius,
      pillRadius: pillRadius,
      gradientBarHeight: tapTargetSize - 2.0,
      gradientBarRadius: tapTargetSize / 2 - 2.0,
      gradientBorderWidth: 2.0,
      dividerWidth: padding / 2,
      priceDisplayWidth: priceDisplayWidth,
      priceDisplayHeight: tapTargetSize - 4.0,
      shimmerHeight: pageWidth * 0.164,
      shimmerRadius: screenEdgePadding,
      buttonRowHeight: buttonRowHeight,
      fieldsBottomSpacer: buttonRowHeight + padding * 2,
      heroBottomInset: padding * 3,
      dragHandleWidth: math.max(32.0, pageWidth * 0.1),
      dragHandleHeight: 4.0,
      dragHandleVerticalPadding: math.max(6.0, padding * 0.75),
      descriptionPadding: EdgeInsets.symmetric(horizontal: screenEdgePadding),
      descriptionHeaderPadding: EdgeInsets.all(padding),
      fieldsPadding: EdgeInsets.only(
        left: screenEdgePadding * 2,
        top: screenEdgePadding,
        bottom: padding,
        right: priceDisplayWidth - screenEdgePadding,
      ),
      buttonRowPadding: EdgeInsets.all(padding),
      costDisplayPadding: EdgeInsets.only(top: padding, right: screenEdgePadding),
    );
  }

  @override
  List<Object?> get props => [
    pageWidth,
    topPadding,
    bottomPadding,
    padding,
    screenEdgePadding,
    cornerRadius,
    appBarHeight,
    titleFontSize,
    sectionHeaderFontSize,
    buttonFontSize,
    bodyFontSize,
    tapTargetSize,
    appBarIconSize,
    cartIconSize,
    sheetTopRadius,
    pillRadius,
    gradientBarHeight,
    gradientBarRadius,
    gradientBorderWidth,
    dividerWidth,
    priceDisplayWidth,
    priceDisplayHeight,
    shimmerHeight,
    shimmerRadius,
    buttonRowHeight,
    fieldsBottomSpacer,
    heroBottomInset,
    dragHandleWidth,
    dragHandleHeight,
    dragHandleVerticalPadding,
    descriptionPadding,
    descriptionHeaderPadding,
    fieldsPadding,
    buttonRowPadding,
    costDisplayPadding,
  ];
}

/// Bilingual snapshot of one buy-layer field. The view resolves the RU or EN
/// strings at render time (against `GlobalLanguageCubit`) so switching language
/// stays reactive; the cubit only keeps the raw data.
@immutable
class BuyLayerFieldData extends Equatable {
  final String id;
  final int orderToDisplay;
  final bool isPriceImage;

  /// EN [ProductField.fieldName], the canonical key used for pricing and cart
  /// data.
  final String canonicalFieldName;

  /// RU [ProductField.fieldNameRu]; empty when the field has no RU name.
  final String fieldNameRu;

  final String handler;

  /// RU hint, `null` when the field has none.
  final String? descriptionRu;

  /// EN hint, `null` when the field has none.
  final String? descriptionEng;

  /// `field_input_list` map: EN value -> RU label.
  final Map<String, String>? inputList;

  /// `price_image` map: EN nominal -> price.
  final Map<String, double>? priceImages;

  const BuyLayerFieldData({
    required this.id,
    required this.orderToDisplay,
    required this.isPriceImage,
    required this.canonicalFieldName,
    required this.fieldNameRu,
    required this.handler,
    required this.descriptionRu,
    required this.descriptionEng,
    required this.inputList,
    required this.priceImages,
  });

  /// Field label, falling back to the EN canonical name when no RU name exists.
  String displayFieldName(bool isEn) => isEn ? canonicalFieldName : (fieldNameRu.isNotEmpty ? fieldNameRu : canonicalFieldName);

  /// Trimmed hint for the active language, `null` when empty.
  String? displayDescription(bool isEn) {
    final raw = isEn ? descriptionEng : descriptionRu;
    final trimmed = raw?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  /// Option labels for the active language. Falls back to the EN price-image
  /// nominal keys when there is no `field_input_list`.
  List<String>? displayOptions(bool isEn) {
    final list = inputList;
    if (list == null || list.isEmpty) return priceImages?.keys.toList();
    return [for (final entry in list.entries) isEn ? entry.key : (entry.value.isNotEmpty ? entry.value : entry.key)];
  }

  /// `priceImages` keyed by the active language's option labels.
  Map<String, double>? displayPriceImages(bool isEn) {
    final prices = priceImages;
    if (!isPriceImage || prices == null || prices.isEmpty) return null;
    final list = inputList;
    if (list == null || list.isEmpty) return prices;
    final mapped = <String, double>{};
    for (final entry in list.entries) {
      final price = prices[entry.key];
      if (price == null) continue;
      mapped[isEn ? entry.key : (entry.value.isNotEmpty ? entry.value : entry.key)] = price;
    }
    return mapped.isEmpty ? null : mapped;
  }

  @override
  List<Object?> get props => [
    id,
    orderToDisplay,
    isPriceImage,
    canonicalFieldName,
    fieldNameRu,
    handler,
    descriptionRu,
    descriptionEng,
    inputList,
    priceImages,
  ];
}

@immutable
class ProductViewState extends Equatable {
  final bool isPageReady;
  final bool isAdmin;
  final bool isAnonymous;
  final bool isFavorite;
  final String? userId;
  final Product? product;
  final bool isFavoriteLoading;
  final bool isCartLoading;
  final ProductViewLayers layer;
  final ProductViewLayout layout;
  final double viewportHeight;
  final double keyboardInset;
  final double? descHeaderHeight;
  final double? descBodyHeight;
  final double? buyHeaderHeight;
  final double? buyFieldsHeight;
  final ProductLayerGeometry geometry;
  final bool hasReachedDescriptionEnd;
  final Color? tintColor;
  //for buy layer
  final bool createBuyLayer;
  final List<ProductField>? productFields;
  final List<BuyLayerFieldData> buyLayerFields;
  final ProductField? imageField;
  final Map<String, double>? priceFunction;
  final bool? isLinearFunction;
  final int? amountOfRequiredFields;
  final bool isEveryFieldSatisfied;
  final Map<String, String>? retrievedData;
  final double precalculatedPrice;
  final String formattedPrice;
  final int itemsInCart;

  const ProductViewState({
    this.isAdmin = false,
    this.isAnonymous = false,
    this.userId,
    this.product,
    this.productFields,
    this.buyLayerFields = const [],
    this.imageField,
    this.layer = ProductViewLayers.groundLayer,
    this.isFavorite = false,
    this.isFavoriteLoading = true,
    this.isEveryFieldSatisfied = false,
    this.retrievedData,
    this.precalculatedPrice = 0,
    this.formattedPrice = '--',
    this.amountOfRequiredFields,
    this.priceFunction,
    this.isLinearFunction,
    this.itemsInCart = 0,
    this.isCartLoading = false,
    this.viewportHeight = 800.0,
    this.keyboardInset = 0.0,
    this.descHeaderHeight,
    this.descBodyHeight,
    this.buyHeaderHeight,
    this.buyFieldsHeight,
    required this.geometry,
    this.hasReachedDescriptionEnd = false,
    this.tintColor,
    this.isPageReady = false,
    this.createBuyLayer = false,
    required this.layout,
  });

  ProductViewState copyWith({
    bool? isPageReady,
    bool? isAdmin,
    bool? isAnonymous,
    String? userId,
    Product? product,
    ProductViewLayers? layer,
    bool? isFavorite,
    bool? isFavoriteLoading,
    ProductViewLayout? layout,
    double? viewportHeight,
    double? keyboardInset,
    double? descHeaderHeight,
    double? descBodyHeight,
    double? buyHeaderHeight,
    double? buyFieldsHeight,
    ProductLayerGeometry? geometry,
    bool? hasReachedDescriptionEnd,
    Color? tintColor,
    //buy
    bool? createBuyLayer,
    List<ProductField>? productFields,
    List<BuyLayerFieldData>? buyLayerFields,
    ProductField? imageField,
    int? amountOfRequiredFields,
    Map<String, double>? priceFunction,
    bool? isLinearFunction,
    bool? isEveryFieldSatisfied,
    Map<String, String>? retrievedData,
    double? precalculatedPrice,
    String? formattedPrice,
    int? itemsInCart,
    bool? isCartLoading,
  }) {
    return ProductViewState(
      isPageReady: isPageReady ?? this.isPageReady,
      isAdmin: isAdmin ?? this.isAdmin,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      userId: userId ?? this.userId,
      layer: layer ?? this.layer,
      product: product ?? this.product,
      isFavorite: isFavorite ?? this.isFavorite,
      isFavoriteLoading: isFavoriteLoading ?? this.isFavoriteLoading,
      viewportHeight: viewportHeight ?? this.viewportHeight,
      keyboardInset: keyboardInset ?? this.keyboardInset,
      descHeaderHeight: descHeaderHeight ?? this.descHeaderHeight,
      descBodyHeight: descBodyHeight ?? this.descBodyHeight,
      buyHeaderHeight: buyHeaderHeight ?? this.buyHeaderHeight,
      buyFieldsHeight: buyFieldsHeight ?? this.buyFieldsHeight,
      geometry: geometry ?? this.geometry,
      hasReachedDescriptionEnd: hasReachedDescriptionEnd ?? this.hasReachedDescriptionEnd,
      tintColor: tintColor ?? this.tintColor,
      //buy
      createBuyLayer: createBuyLayer ?? this.createBuyLayer,
      productFields: productFields ?? this.productFields,
      buyLayerFields: buyLayerFields ?? this.buyLayerFields,
      imageField: imageField ?? this.imageField,
      priceFunction: priceFunction ?? this.priceFunction,
      isLinearFunction: isLinearFunction ?? this.isLinearFunction,
      amountOfRequiredFields: amountOfRequiredFields ?? this.amountOfRequiredFields,
      isEveryFieldSatisfied: isEveryFieldSatisfied ?? this.isEveryFieldSatisfied,
      precalculatedPrice: precalculatedPrice ?? this.precalculatedPrice,
      formattedPrice: formattedPrice ?? this.formattedPrice,
      retrievedData: retrievedData ?? this.retrievedData,
      itemsInCart: itemsInCart ?? this.itemsInCart,
      isCartLoading: isCartLoading ?? this.isCartLoading,
      layout: layout ?? this.layout,
    );
  }

  @override
  List<Object?> get props => [
    isPageReady,
    isAdmin,
    isAnonymous,
    userId,
    product,
    layer,
    isFavorite,
    isFavoriteLoading,
    layout,
    viewportHeight,
    keyboardInset,
    descHeaderHeight,
    descBodyHeight,
    buyHeaderHeight,
    buyFieldsHeight,
    geometry,
    hasReachedDescriptionEnd,
    //buy
    createBuyLayer,
    productFields,
    buyLayerFields,
    imageField,
    amountOfRequiredFields,
    priceFunction,
    isLinearFunction,
    isEveryFieldSatisfied,
    retrievedData,
    precalculatedPrice,
    formattedPrice,
    itemsInCart,
    isCartLoading,
  ];
}

class ProductViewCubit extends Cubit<ProductViewState> {
  final DatabaseBloc _databaseBloc;
  final CartBloc _cartBloc;
  final AppLayoutCubit _appLayoutCubit;
  late final StreamSubscription _databaseSubscription;
  late final StreamSubscription _cartSubscription;
  late final StreamSubscription _layoutSubscription;
  ProductViewCubit({
    required DatabaseBloc databaseBloc,
    required CartBloc cartBloc,
    required AppLayoutCubit layoutCubit,
    required bool isAdmin,
    required bool isAnonymous,
    required String userId,
    required Product product,
    required List<ProductField>? productFields,
    required Color? tintColor,
  }) : _databaseBloc = databaseBloc,
       _cartBloc = cartBloc,
       _appLayoutCubit = layoutCubit,
       super(
         _initialState(ProductViewLayout.fromAppLayout(layoutCubit.state)),
       ) {
    //
    //
    final sortedFields = _sortFields(productFields);
    final ProductField? imageField = sortedFields.where((element) => element.isPriceImage).firstOrNull;

    emit(
      state.copyWith(
        isAdmin: isAdmin,
        isAnonymous: isAnonymous,
        userId: userId,
        product: product,
        productFields: productFields == null ? null : sortedFields,
        buyLayerFields: _buildBuyLayerFields(sortedFields),
        imageField: imageField,
        amountOfRequiredFields: productFields?.length,
        priceFunction: imageField?.priceImages,
        isLinearFunction: imageField?.handler == 'InputField',
        isFavoriteLoading: false,
        isFavorite:
            databaseBloc.state.userPreferences?.any(
              ((element) => element.id == product.id),
            ) ??
            false,
        tintColor: tintColor,
      ),
    );
    _databaseSubscription = _databaseBloc.stream.listen((databaseState) {
      _syncDabaseData(databaseState);
    });
    _cartSubscription = _cartBloc.stream.listen((cartState) {
      _syncCartData(cartState);
    });
    _layoutSubscription = _appLayoutCubit.stream.listen((layoutState) {
      _syncLayout(layoutState);
    });
  }

  static ProductViewState _initialState(ProductViewLayout layout) {
    return ProductViewState(
      layout: layout,
      geometry: _solveGeometry(
        layout: layout,
        viewportHeight: 800.0,
        keyboardInset: 0.0,
      ),
    );
  }

  static ProductLayerGeometry _solveGeometry({
    required ProductViewLayout layout,
    required double viewportHeight,
    required double keyboardInset,
    double? descHeaderHeight,
    double? descBodyHeight,
    double? buyHeaderHeight,
    double? buyFieldsHeight,
  }) {
    return ProductLayerGeometry.solve(
      viewportHeight: viewportHeight,
      pageWidth: layout.pageWidth,
      topPadding: layout.topPadding,
      bottomPadding: layout.bottomPadding,
      keyboardInset: keyboardInset,
      appBarHeight: layout.appBarHeight,
      padding: layout.padding,
      tapTargetSize: layout.tapTargetSize,
      buttonRowHeight: layout.buttonRowHeight,
      priceDisplayHeight: layout.priceDisplayHeight,
      heroBottomInset: layout.heroBottomInset,
      descHeaderHeight: descHeaderHeight,
      descBodyHeight: descBodyHeight,
      buyHeaderHeight: buyHeaderHeight,
      buyFieldsHeight: buyFieldsHeight,
    );
  }

  void _syncLayout(AppLayoutState appLayout) {
    final newLayout = ProductViewLayout.fromAppLayout(appLayout);
    _recomputeGeometry(layout: newLayout);
  }

  void _syncDabaseData(DatabaseState databaseState) {
    if (databaseState.states == DatabaseStates.userPreferencesAdded ||
        databaseState.states == DatabaseStates.userPreferencesDeleted ||
        databaseState.states == DatabaseStates.userPreferencesFetched ||
        databaseState.states == DatabaseStates.userPreferencesNotAdded ||
        databaseState.states == DatabaseStates.userPreferencesNotDeleted ||
        databaseState.states == DatabaseStates.userPreferencesNotFetched) {
      emit(
        state.copyWith(
          isFavoriteLoading: false,
          isFavorite:
              databaseState.userPreferences?.any(
                ((element) => element.id == state.product?.id),
              ) ??
              false,
        ),
      );
    }
    if (databaseState.states == DatabaseStates.fieldsFetched || databaseState.states == DatabaseStates.fieldsNotFetched) {
      final product = state.product;
      if (product == null) return;
      List<ProductField> fields = _sortFields(databaseState.cachedProductFields?[product.id]);
      final imageField = fields.where((element) => element.isPriceImage).firstOrNull;
      emit(
        state.copyWith(
          imageField: imageField,
          productFields: fields,
          buyLayerFields: _buildBuyLayerFields(fields),
          amountOfRequiredFields: fields.length,
          priceFunction: imageField?.priceImages,
          isLinearFunction: imageField?.handler == 'InputField',
        ),
      );
    }
  }

  void _syncCartData(CartState cartState) {
    if (cartState.states != CartStates.loading) {
      emit(
        state.copyWith(
          itemsInCart: cartState.productCartItemAmount,
          isCartLoading: false,
        ),
      );
    }
    if (cartState.states == CartStates.failedToAdd || cartState.states == CartStates.failedToDeleteLastAddedProductCartItem) {
      AppToast.show(msg: 'failed');
      emit(state.copyWith(isCartLoading: false));
    }
  }

  void setViewportMetrics({
    required double viewportHeight,
    required double keyboardInset,
  }) {
    if (!viewportHeight.isFinite || viewportHeight <= 0) return;
    final double safeKeyboard = keyboardInset.isFinite && keyboardInset >= 0 ? keyboardInset : 0.0;
    if ((state.viewportHeight - viewportHeight).abs() < 0.5 && (state.keyboardInset - safeKeyboard).abs() < 0.5) {
      return;
    }
    _recomputeGeometry(
      viewportHeight: viewportHeight,
      keyboardInset: safeKeyboard,
    );
  }

  void updateMeasuredHeights({
    double? descHeaderHeight,
    double? descBodyHeight,
    double? buyHeaderHeight,
    double? buyFieldsHeight,
  }) {
    final double? nextDescHeader = _acceptDelta(state.descHeaderHeight, descHeaderHeight);
    final double? nextDescBody = _acceptDelta(state.descBodyHeight, descBodyHeight);
    final double? nextBuyHeader = _acceptDelta(state.buyHeaderHeight, buyHeaderHeight);
    final double? nextBuyFields = _acceptDelta(state.buyFieldsHeight, buyFieldsHeight);

    if (nextDescHeader == null && nextDescBody == null && nextBuyHeader == null && nextBuyFields == null) {
      return;
    }

    _recomputeGeometry(
      descHeaderHeight: nextDescHeader ?? state.descHeaderHeight,
      descBodyHeight: nextDescBody ?? state.descBodyHeight,
      buyHeaderHeight: nextBuyHeader ?? state.buyHeaderHeight,
      buyFieldsHeight: nextBuyFields ?? state.buyFieldsHeight,
    );
  }

  double? _acceptDelta(double? current, double? incoming) {
    if (incoming == null || !incoming.isFinite || incoming <= 0) return null;
    if (current != null && (current - incoming).abs() < 0.5) return null;
    return incoming;
  }

  void _recomputeGeometry({
    ProductViewLayout? layout,
    double? viewportHeight,
    double? keyboardInset,
    double? descHeaderHeight,
    double? descBodyHeight,
    double? buyHeaderHeight,
    double? buyFieldsHeight,
  }) {
    final ProductViewLayout nextLayout = layout ?? state.layout;
    final double nextViewport = viewportHeight ?? state.viewportHeight;
    final double nextKeyboard = keyboardInset ?? state.keyboardInset;
    final double? nextDescHeader = descHeaderHeight ?? state.descHeaderHeight;
    final double? nextDescBody = descBodyHeight ?? state.descBodyHeight;
    final double? nextBuyHeader = buyHeaderHeight ?? state.buyHeaderHeight;
    final double? nextBuyFields = buyFieldsHeight ?? state.buyFieldsHeight;

    final ProductLayerGeometry nextGeometry = _solveGeometry(
      layout: nextLayout,
      viewportHeight: nextViewport,
      keyboardInset: nextKeyboard,
      descHeaderHeight: nextDescHeader,
      descBodyHeight: nextDescBody,
      buyHeaderHeight: nextBuyHeader,
      buyFieldsHeight: nextBuyFields,
    );

    ProductViewLayers nextLayer = state.layer;
    if (nextLayer == ProductViewLayers.descriptionLayer && !nextGeometry.hasDistinctDescriptionLayer) {
      nextLayer = ProductViewLayers.groundLayer;
    }

    // A description that fully fits on the ground layer is already "read".
    final bool fullyVisibleOnGround =
        state.isPageReady && nextDescBody != null && nextDescBody > 0 && !nextGeometry.hasDistinctDescriptionLayer;
    final bool nextReachedEnd = state.hasReachedDescriptionEnd || fullyVisibleOnGround;

    emit(
      state.copyWith(
        layout: nextLayout,
        viewportHeight: nextViewport,
        keyboardInset: nextKeyboard,
        descHeaderHeight: nextDescHeader,
        descBodyHeight: nextDescBody,
        buyHeaderHeight: nextBuyHeader,
        buyFieldsHeight: nextBuyFields,
        geometry: nextGeometry,
        layer: nextLayer,
        hasReachedDescriptionEnd: nextReachedEnd,
      ),
    );
  }

  void markDescriptionEndReached() {
    if (state.hasReachedDescriptionEnd) return;
    emit(state.copyWith(hasReachedDescriptionEnd: true));
  }

  void setActiveLayer(ProductViewLayers target) {
    ProductViewLayers normalized = (target == ProductViewLayers.descriptionLayer && !state.geometry.hasDistinctDescriptionLayer)
        ? ProductViewLayers.groundLayer
        : target;
    // The buy layer is gated behind the description reading progress.
    if (normalized == ProductViewLayers.buyLayer && !state.hasReachedDescriptionEnd) {
      normalized = state.geometry.hasDistinctDescriptionLayer
          ? ProductViewLayers.descriptionLayer
          : ProductViewLayers.groundLayer;
    }
    if (state.layer == normalized) return;
    emit(state.copyWith(layer: normalized));
  }

  void setFavoriteLoadingStateTrue() {
    emit(state.copyWith(isFavoriteLoading: true));
  }

  void setcartLoadingStateTrue() {
    emit(state.copyWith(isCartLoading: true));
  }

  void setPageReadyTrue() {
    if (state.isPageReady && state.createBuyLayer) return;
    emit(state.copyWith(isPageReady: true, createBuyLayer: true));
  }

  //buy layer ----------------------------------------------------------

  void onUserInput({required String fieldName, required String dataReceived}) {
    final inputMap = Map<String, String>.from(state.retrievedData ?? <String, String>{});
    final field = state.productFields?.where((element) => element.fieldName == fieldName).firstOrNull;
    final canonicalValue = _resolveCanonicalValue(field, dataReceived);

    if (canonicalValue.isEmpty) {
      inputMap.remove(fieldName);
    } else {
      inputMap[fieldName] = canonicalValue;
    }

    final double precalculatedPrice = _precalculatePrice(inputMap);
    final bool isEveryFieldSatisfied = _areAllFieldsSatisfied(inputMap, precalculatedPrice);

    emit(
      state.copyWith(
        isEveryFieldSatisfied: isEveryFieldSatisfied,
        precalculatedPrice: precalculatedPrice,
        formattedPrice: precalculatedPrice <= 0 ? '--' : _formatRubPrice(precalculatedPrice),
        retrievedData: inputMap,
      ),
    );
  }

  /// Sorts fields once by display order so views never mutate state lists.
  List<ProductField> _sortFields(List<ProductField>? fields) {
    final sorted = [...?fields];
    sorted.sort((a, b) => a.orderToDisplay.compareTo(b.orderToDisplay));
    return sorted;
  }

  /// Maps every [ProductField] into a bilingual [BuyLayerFieldData] snapshot.
  List<BuyLayerFieldData> _buildBuyLayerFields(List<ProductField> fields) {
    return [for (final field in fields) _buildBuyLayerField(field)];
  }

  BuyLayerFieldData _buildBuyLayerField(ProductField field) {
    return BuyLayerFieldData(
      id: field.id,
      orderToDisplay: field.orderToDisplay,
      isPriceImage: field.isPriceImage,
      canonicalFieldName: field.fieldName,
      fieldNameRu: field.fieldNameRu,
      handler: field.handler,
      descriptionRu: field.fieldDescriptionRu,
      descriptionEng: field.fieldDescriptionEng,
      inputList: field.fieldInputList,
      priceImages: field.priceImages,
    );
  }

  /// Formats a RUB amount without trailing `.00` and with two decimals when a
  /// fractional part exists (e.g. `431 ₽`, `98.90 ₽`).
  String _formatRubPrice(double price) {
    final rounded = double.parse(price.toStringAsFixed(2));
    final isWhole = rounded == rounded.truncateToDouble();
    final value = isWhole ? rounded.toStringAsFixed(0) : rounded.toStringAsFixed(2);
    return '$value ₽';
  }

  /// Maps the value the widget reported (the displayed RU/EN label for list
  /// fields, raw text for inputs) to the canonical EN value stored in
  /// `field_input_list.value` and used as the `price_image.nominal` key.
  String _resolveCanonicalValue(ProductField? field, String dataReceived) {
    if (field == null || field.handler == 'InputField') return dataReceived.trim();
    final inputList = field.fieldInputList;
    if (inputList == null || inputList.isEmpty) return dataReceived.trim();
    for (final entry in inputList.entries) {
      final displayValue = entry.value.isNotEmpty ? entry.value : entry.key;
      if (displayValue == dataReceived || entry.key == dataReceived) {
        return entry.key;
      }
    }
    return dataReceived.trim();
  }

  /// Derives the price from the price-image field only, so editing a non-price
  /// field never clears or overwrites the precalculated price.
  double _precalculatePrice(Map<String, String> inputMap) {
    final imageField = state.imageField;
    if (imageField == null) return 0;
    final priceInput = inputMap[imageField.fieldName];
    if (priceInput == null || priceInput.isEmpty) return 0;

    final priceFunction = state.priceFunction;
    if (state.isLinearFunction == true) {
      final quantity = double.tryParse(priceInput.replaceAll(',', '.'));
      final unitRate = priceFunction?.values.firstOrNull;
      if (quantity == null || unitRate == null) return 0;
      if (!quantity.isFinite || quantity <= 0) return 0;
      if (!unitRate.isFinite || unitRate <= 0) return 0;
      return double.parse((quantity * unitRate).toStringAsFixed(2));
    }

    final price = priceFunction?[priceInput];
    if (price == null || !price.isFinite || price <= 0) return 0;
    return price;
  }

  /// True only when every field has a value and a strictly positive price has
  /// been derived from the price-image field.
  bool _areAllFieldsSatisfied(Map<String, String> inputMap, double precalculatedPrice) {
    final fields = state.productFields;
    if (fields == null || fields.isEmpty) return false;
    if (precalculatedPrice <= 0) return false;
    return fields.every((field) => inputMap[field.fieldName]?.trim().isNotEmpty ?? false);
  }

  @override
  Future<void> close() {
    _databaseSubscription.cancel();
    _cartSubscription.cancel();
    _layoutSubscription.cancel();
    return super.close();
  }
}
