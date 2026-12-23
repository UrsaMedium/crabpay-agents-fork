import 'dart:async';

import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_event.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_state.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/cart_bloc/cart_bloc.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/cart_bloc/cart_bloc_event.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/cart_item_model.dart';
import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/driver/product_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/view/material/material_product_view_ground.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/view/web_material/web_material_product_view.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crabpay/core/app_services/app_toast.dart';
import 'package:go_router/go_router.dart';

class ProductViewDriver extends StatefulWidget {
  static const routeName = 'card_view';
  final String productId; //also tag identoty
  final String tag;
  const ProductViewDriver({
    super.key,
    required this.productId,
    required this.tag,
  });

  @override
  State<ProductViewDriver> createState() => _ProductViewDriverState();
}

class _ProductViewDriverState extends State<ProductViewDriver> with SingleTickerProviderStateMixin {
  ProductViewCubit? _productViewCubit;
  late final String heroTag;
  late final AnimationController _sheetController;
  final ValueNotifier<bool> _isDraggingSheet = ValueNotifier<bool>(false);
  final ScrollController _descriptionScrollController = ScrollController();
  double _dragStartProgress = 0.0;
  bool _isScrollHandoffActive = false;
  bool _canOpenBuyForCurrentGesture = false;
  bool _isHydrating = false;
  bool _hasRedirected = false;
  StreamSubscription<ProductViewState>? _cubitSubscription;

  ProductViewCubit get _cubit => _productViewCubit!;

  @override
  void initState() {
    super.initState();
    heroTag = widget.tag;
    _sheetController = AnimationController.unbounded(
      vsync: this,
      value: 0.0,
    );

    final databaseState = context.read<DatabaseBloc>().state;
    final products = databaseState.products;

    if (products == null) {
      if (kIsWeb && !_isDatabaseLoadFinished(databaseState)) {
        _isHydrating = true;
      } else {
        _redirectToHomeOnce();
      }
      return;
    }

    final theProduct = products.where((aProduct) => aProduct.id == widget.productId).firstOrNull;

    if (theProduct == null) {
      _redirectToHomeOnce();
      return;
    }

    _hydrateProduct(theProduct);
  }

  bool _isDatabaseLoadFinished(DatabaseState state) {
    return state.products != null ||
        state.states == DatabaseStates.notInitialized ||
        state.states == DatabaseStates.productsNotFetched ||
        state.states == DatabaseStates.fail;
  }

  void _redirectToHomeOnce() {
    if (_hasRedirected) return;
    _hasRedirected = true;
    _isHydrating = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.go(AppRoutes.home.path);
    });
  }

  void _hydrateProduct(Product theProduct, {bool updateViewportMetrics = false}) {
    if (_productViewCubit != null || !mounted) return;

    context.read<CartBloc>().add(
      CartEventFetchProductCartItemAmount(
        userId: context.read<AuthBloc>().state.currentUser.id,
        productId: theProduct.id,
      ),
    );

    final productFields = context.read<DatabaseBloc>().state.cachedProductFields?[widget.productId];

    final tintColor = context.read<DatabaseBloc>().state.cachedProductImageDominantColor?[theProduct.id];

    _productViewCubit = ProductViewCubit(
      databaseBloc: context.read<DatabaseBloc>(),
      cartBloc: context.read<CartBloc>(),
      layoutCubit: context.read<AppLayoutCubit>(),
      isAdmin: context.read<AuthBloc>().state.currentUser.isAdmin,
      isAnonymous: context.read<AuthBloc>().state.currentUser.isAnonymous,
      userId: context.read<AuthBloc>().state.currentUser.id,
      product: theProduct,
      productFields: productFields,
      tintColor: tintColor == null ? null : Color(tintColor),
    );
    _cubitSubscription = _productViewCubit!.stream.listen((state) {
      if (state.layer == ProductViewLayers.descriptionLayer) {
        _scheduleDescriptionEndCheck();
      }
      if (!_isDraggingSheet.value && !_sheetController.isAnimating) {
        final double expectedProgress = state.geometry.progressForLayer(state.layer);
        if ((_sheetController.value - expectedProgress).abs() >= 0.001) {
          _sheetController.value = expectedProgress;
        }
      }
    });

    if (updateViewportMetrics && !_productViewCubit!.isClosed) {
      _productViewCubit!.setViewportMetrics(
        viewportHeight: MediaQuery.heightOf(context),
        keyboardInset: MediaQuery.viewInsetsOf(context).bottom,
      );
    }
  }

  void _onDatabaseStateChanged(BuildContext context, DatabaseState state) {
    if (!mounted || _productViewCubit != null) return;
    final products = state.products;
    if (products == null) {
      if (_isDatabaseLoadFinished(state)) {
        _redirectToHomeOnce();
      }
      return;
    }
    final theProduct = products.where((aProduct) => aProduct.id == widget.productId).firstOrNull;
    if (theProduct == null) {
      _redirectToHomeOnce();
      return;
    }
    setState(() {
      _isHydrating = false;
      _hydrateProduct(theProduct, updateViewportMetrics: true);
    });
  }

  @override
  void didChangeDependencies() {
    if (_productViewCubit != null && !_productViewCubit!.isClosed) {
      _productViewCubit!.setViewportMetrics(
        viewportHeight: MediaQuery.heightOf(context),
        keyboardInset: MediaQuery.viewInsetsOf(context).bottom,
      );
    }
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    _cubitSubscription?.cancel();
    _sheetController.dispose();
    _isDraggingSheet.dispose();
    _descriptionScrollController.dispose();
    _productViewCubit?.close();
    super.dispose();
  }

  void _onSheetDragStart() {
    if (!_cubit.state.isPageReady) return;
    _sheetController.stop();
    _dragStartProgress = _sheetController.value;
    _canOpenBuyForCurrentGesture = _cubit.state.hasReachedDescriptionEnd;
    _isDraggingSheet.value = true;
  }

  void _onSheetDragUpdate(double dy) {
    if (!_cubit.state.isPageReady) return;
    if (!_isDraggingSheet.value) {
      _onSheetDragStart();
    }
    final ProductLayerGeometry geometry = _cubit.state.geometry;
    final double current = _sheetController.value;
    final double delta = geometry.deltaProgressForDrag(
      currentProgress: current,
      dy: dy,
    );

    // Classify the gesture by where it started (same thresholds as
    // `resolveSnap`) so behaviour is stable for the whole drag.
    final bool startedInBuy = _dragStartProgress > 1.5;
    final bool startedInDescription = geometry.hasDistinctDescriptionLayer && _dragStartProgress >= 0.25 && !startedInBuy;
    final double maxUp = _canOpenBuyForCurrentGesture ? 2.0 : (geometry.hasDistinctDescriptionLayer ? 1.0 : 0.0);

    double next = current + delta;
    if (!geometry.hasDistinctDescriptionLayer) {
      // 2-stop mode: buy never pulls past ground into the dismiss zone.
      next = next.clamp(startedInBuy ? 0.0 : -0.5, maxUp);
    } else if (startedInBuy) {
      // Sliding down from buy tracks the finger 1:1 and stops at the
      // description stop; it must never collapse straight to 1.0 in one frame.
      next = next.clamp(1.0, 2.0);
    } else if (startedInDescription) {
      // Dragging down from the description layer is a damped pull-to-dismiss.
      if (current < 1.0 || (current == 1.0 && dy > 0)) {
        next = (current + delta * 0.6).clamp(0.35, 1.0);
      } else {
        next = next.clamp(1.0, maxUp);
      }
    } else {
      next = next.clamp(-0.5, maxUp);
    }
    _sheetController.value = next;
  }

  void _onSheetDragEnd(double velocity) {
    if (!_cubit.state.isPageReady) return;
    _isDraggingSheet.value = false;
    final snap = _cubit.state.geometry.resolveSnap(
      startProgress: _dragStartProgress,
      currentProgress: _sheetController.value,
      velocity: velocity,
      canOpenBuyLayer: _canOpenBuyForCurrentGesture,
    );
    if (snap.shouldDismiss) {
      _onBackButtonPressed();
      return;
    }
    _animateToLayer(snap.targetLayer);
  }

  void _onSheetDragCancel() {
    if (!_isDraggingSheet.value) return;
    _isDraggingSheet.value = false;
    _animateToLayer(_cubit.state.layer);
  }

  void _animateToLayer(ProductViewLayers target) {
    if (!_cubit.state.isPageReady) return;
    _cubit.setActiveLayer(target);
    final double currentProgress = _sheetController.value;
    final double targetProgress = _cubit.state.geometry.progressForLayer(_cubit.state.layer);
    if ((currentProgress - targetProgress).abs() < 0.001) {
      _sheetController.value = targetProgress;
      return;
    }
    // Sliding back down from the buy layer (buy -> description/ground) covers a
    // full segment, so it settles with a slightly longer ease-out than the
    // upward steps. Keep both in the same order of magnitude so the reverse
    // direction does not feel sluggish.
    final bool isReversing = targetProgress < currentProgress;
    _sheetController.animateTo(
      targetProgress,
      duration: isReversing ? const Duration(milliseconds: 260) : const Duration(milliseconds: 180),
      curve: isReversing ? Curves.easeOutCubic : Curves.easeOutQuart,
    );
  }

  void _onBackButtonPressed() {
    if (GoRouter.of(context).canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home.path);
    }
  }

  void _onFavoritePressed(BuildContext context) {
    if (_cubit.state.isAnonymous) {
      AppToast.show(msg: context.l10n.signIn);
      return;
    }
    if (_cubit.state.isFavoriteLoading) {
      AppToast.show(msg: context.l10n.pleaseWait);
      return;
    }
    _cubit.setFavoriteLoadingStateTrue();
    if (_cubit.state.isFavorite) {
      context.read<DatabaseBloc>().add(
        DatabaseEventDeleteUserPreference(
          product: _cubit.state.product!,
          userId: _cubit.state.userId!,
        ),
      );
    } else {
      context.read<DatabaseBloc>().add(
        DatabaseEventAddUserPreference(
          product: _cubit.state.product!,
          userId: _cubit.state.userId!,
        ),
      );
    }
  }

  //buy layer

  void _onDescriptionScroll(ScrollNotification notification) {
    if (notification is ScrollStartNotification) {
      _canOpenBuyForCurrentGesture = _cubit.state.hasReachedDescriptionEnd;
    }
    if (notification is ScrollUpdateNotification || notification is OverscrollNotification) {
      _checkDescriptionEndVisible();
    }
    _handleBoundaryScroll(notification, canDragUp: true, canDragDown: true);
  }

  void _onBuyScroll(ScrollNotification notification) {
    _handleBoundaryScroll(notification, canDragUp: false, canDragDown: true);
  }

  /// Marks the description as read once its last line is on screen.
  void _checkDescriptionEndVisible() {
    if (_cubit.state.hasReachedDescriptionEnd) return;
    if (!_descriptionScrollController.hasClients) return;
    final ScrollPosition position = _descriptionScrollController.position;
    if (!position.hasContentDimensions) return;
    if (position.maxScrollExtent <= 8.0 || position.pixels >= position.maxScrollExtent - 8.0) {
      _cubit.markDescriptionEndReached();
    }
  }

  void _scheduleDescriptionEndCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _checkDescriptionEndVisible();
    });
  }

  void _handleBoundaryScroll(
    ScrollNotification notification, {
    required bool canDragUp,
    required bool canDragDown,
  }) {
    if (!_cubit.state.isPageReady) return;

    if (notification is OverscrollNotification && notification.dragDetails != null) {
      final double dy = notification.dragDetails!.delta.dy;
      final bool isAtTop = notification.metrics.pixels <= notification.metrics.minScrollExtent + 0.5;
      final bool isAtBottom = notification.metrics.pixels >= notification.metrics.maxScrollExtent - 0.5;

      final bool wantsUpFromBottom = canDragUp && isAtBottom && dy < 0;
      // Reading gate: reaching the bottom only unlocks the buy layer for the
      // *next* gesture, so the user sees the closing words and the label flips.
      if (wantsUpFromBottom && !_canOpenBuyForCurrentGesture) return;

      if ((canDragDown && isAtTop && dy > 0) || wantsUpFromBottom) {
        if (!_isScrollHandoffActive) {
          _isScrollHandoffActive = true;
          _onSheetDragStart();
        }
        _onSheetDragUpdate(dy);
      }
    } else if (notification is ScrollUpdateNotification && _isScrollHandoffActive && notification.dragDetails != null) {
      final double dy = notification.dragDetails!.delta.dy;
      if (dy != 0) {
        _onSheetDragUpdate(dy);
      }
    } else if (notification is ScrollEndNotification && _isScrollHandoffActive) {
      _isScrollHandoffActive = false;
      final double velocity = notification.dragDetails?.primaryVelocity ?? 0.0;
      _onSheetDragEnd(velocity);
    }
  }

  void _onUserInput({
    required BuildContext context,
    required String fieldName,
    required String inputData,
  }) {
    _cubit.onUserInput(
      fieldName: fieldName,
      dataReceived: inputData,
    );
  }

  void _onCartIconPressed(BuildContext context) {
    context.go(AppRoutes.cart.path);
  }

  void _onAddCartItemPressed(BuildContext context) {
    if (_cubit.state.isEveryFieldSatisfied) {
      CartItem cartItem = CartItem(
        id: '',
        userId: context.read<AuthBloc>().state.currentUser.id,
        userName:
            context.read<AuthBloc>().state.currentUser.email ?? 'AnonUser-id:${context.read<AuthBloc>().state.currentUser.id}',
        productId: _cubit.state.product?.id ?? 'error',
        productName: _cubit.state.product?.name ?? 'error',
        purchaseData: _cubit.state.retrievedData ?? {},
        currency: 'rubDefault',
        checkoutPrice: _cubit.state.precalculatedPrice,
        status: 'created',
        createdAt: DateTime.now(),
      );
      context.read<CartBloc>().add(
        CartEventAddCartItem(
          cartItem: cartItem,
          userId: context.read<AuthBloc>().state.currentUser.id,
        ),
      );
    } else {
      AppToast.show(msg: context.l10n.fillAllTheFields);
    }
  }

  void _onDeleteLastAddedItem(BuildContext context) {
    if (_cubit.state.itemsInCart > 0 && _cubit.state.product != null && !_cubit.state.isCartLoading) {
      _cubit.setcartLoadingStateTrue();
      context.read<CartBloc>().add(
        CartEventDeleteLastAddedProductCartItem(
          userId: context.read<AuthBloc>().state.currentUser.id,
          productId: _cubit.state.product!.id,
        ),
      );
    }
  }

  void _onPageTransitionEnd() {
    if (!mounted || _cubit.isClosed) return;
    _cubit.setPageReadyTrue();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DatabaseBloc, DatabaseState>(
      listener: _onDatabaseStateChanged,
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final cubit = _productViewCubit;
    if (cubit == null) {
      if (kIsWeb && _isHydrating) {
        return _buildWebHydrationPlaceholder(context);
      }
      return const SizedBox.shrink();
    }
    return BlocProvider.value(
      value: cubit,
      child: Builder(
        builder: (context) {
          final layout = context.select<ProductViewCubit, ProductViewLayout>(
            (cubit) => cubit.state.layout,
          );
          if (kIsWeb) {
            return WebMaterialProductView(
              tag: heroTag,
              layout: layout,
              sheetProgress: _sheetController,
              isDraggingSheet: _isDraggingSheet,
              onBackButtonPressed: _onBackButtonPressed,
              onFavoritePressed: () => _onFavoritePressed(context),
              onSheetDragStart: _onSheetDragStart,
              onSheetDragUpdate: _onSheetDragUpdate,
              onSheetDragEnd: _onSheetDragEnd,
              onSheetDragCancel: _onSheetDragCancel,
              onHeroTapped: () {},
              onDescriptionHeaderTapped: () {
                final ProductViewState state = _cubit.state;
                if (state.layer == ProductViewLayers.groundLayer) {
                  _animateToLayer(
                    state.geometry.hasDistinctDescriptionLayer
                        ? ProductViewLayers.descriptionLayer
                        : ProductViewLayers.buyLayer,
                  );
                } else if (state.layer == ProductViewLayers.buyLayer) {
                  _animateToLayer(
                    state.geometry.hasDistinctDescriptionLayer
                        ? ProductViewLayers.descriptionLayer
                        : ProductViewLayers.groundLayer,
                  );
                }
              },
              onBuyHeaderTapped: () {
                final state = _cubit.state;
                if (state.layer == ProductViewLayers.buyLayer) return;
                if (state.hasReachedDescriptionEnd) {
                  _animateToLayer(ProductViewLayers.buyLayer);
                } else if (state.geometry.hasDistinctDescriptionLayer) {
                  _animateToLayer(ProductViewLayers.descriptionLayer);
                }
              },
              descriptionScrollController: _descriptionScrollController,
              onDescriptionScroll: _onDescriptionScroll,
              onBuyScroll: _onBuyScroll,
              onViewportMetricsChanged: (viewportHeight, keyboardInset) {
                if (!mounted || _cubit.isClosed) return;
                _cubit.setViewportMetrics(
                  viewportHeight: viewportHeight,
                  keyboardInset: keyboardInset,
                );
              },
              onDescHeaderSizeChanged: (size) {
                if (!mounted || _cubit.isClosed) return;
                _cubit.updateMeasuredHeights(descHeaderHeight: size.height);
              },
              onDescBodySizeChanged: (size) {
                if (!mounted || _cubit.isClosed) return;
                _cubit.updateMeasuredHeights(descBodyHeight: size.height);
              },
              onBuyHeaderSizeChanged: (size) {
                if (!mounted || _cubit.isClosed) return;
                _cubit.updateMeasuredHeights(buyHeaderHeight: size.height);
              },
              onBuyFieldsSizeChanged: (size) {
                if (!mounted || _cubit.isClosed) return;
                _cubit.updateMeasuredHeights(buyFieldsHeight: size.height);
              },
              onAddCartItemPressed: () => _onAddCartItemPressed(context),
              onCartIconPressed: () => _onCartIconPressed(context),
              onDeleteLastAddedItem: () => _onDeleteLastAddedItem(context),
              onUserInput: (p0, p1) => _onUserInput(context: context, fieldName: p0, inputData: p1),
              onPageTransitionEnd: _onPageTransitionEnd,
            );
          }
          final materialAndroidView = MaterialProductView(
            tag: heroTag,
            layout: layout,
            sheetProgress: _sheetController,
            isDraggingSheet: _isDraggingSheet,
            onBackButtonPressed: _onBackButtonPressed,
            onFavoritePressed: () => _onFavoritePressed(context),
            onSheetDragStart: _onSheetDragStart,
            onSheetDragUpdate: _onSheetDragUpdate,
            onSheetDragEnd: _onSheetDragEnd,
            onSheetDragCancel: _onSheetDragCancel,
            onHeroTapped: () {},
            onDescriptionHeaderTapped: () {
              final ProductViewState state = _cubit.state;
              if (state.layer == ProductViewLayers.groundLayer) {
                _animateToLayer(
                  state.geometry.hasDistinctDescriptionLayer ? ProductViewLayers.descriptionLayer : ProductViewLayers.buyLayer,
                );
              } else if (state.layer == ProductViewLayers.buyLayer) {
                _animateToLayer(
                  state.geometry.hasDistinctDescriptionLayer
                      ? ProductViewLayers.descriptionLayer
                      : ProductViewLayers.groundLayer,
                );
              }
            },
            onBuyHeaderTapped: () {
              final state = _cubit.state;
              if (state.layer == ProductViewLayers.buyLayer) return;
              if (state.hasReachedDescriptionEnd) {
                _animateToLayer(ProductViewLayers.buyLayer);
              } else if (state.geometry.hasDistinctDescriptionLayer) {
                _animateToLayer(ProductViewLayers.descriptionLayer);
              }
            },
            descriptionScrollController: _descriptionScrollController,
            onDescriptionScroll: _onDescriptionScroll,
            onBuyScroll: _onBuyScroll,
            onViewportMetricsChanged: (viewportHeight, keyboardInset) {
              if (!mounted || _cubit.isClosed) return;
              _cubit.setViewportMetrics(
                viewportHeight: viewportHeight,
                keyboardInset: keyboardInset,
              );
            },
            onDescHeaderSizeChanged: (size) {
              if (!mounted || _cubit.isClosed) return;
              _cubit.updateMeasuredHeights(descHeaderHeight: size.height);
            },
            onDescBodySizeChanged: (size) {
              if (!mounted || _cubit.isClosed) return;
              _cubit.updateMeasuredHeights(descBodyHeight: size.height);
            },
            onBuyHeaderSizeChanged: (size) {
              if (!mounted || _cubit.isClosed) return;
              _cubit.updateMeasuredHeights(buyHeaderHeight: size.height);
            },
            onBuyFieldsSizeChanged: (size) {
              if (!mounted || _cubit.isClosed) return;
              _cubit.updateMeasuredHeights(buyFieldsHeight: size.height);
            },
            onAddCartItemPressed: () => _onAddCartItemPressed(context),
            onCartIconPressed: () => _onCartIconPressed(context),
            onDeleteLastAddedItem: () => _onDeleteLastAddedItem(context),
            onUserInput: (p0, p1) => _onUserInput(context: context, fieldName: p0, inputData: p1),
            onPageTransitionEnd: _onPageTransitionEnd,
          );

          if (defaultTargetPlatform == TargetPlatform.iOS) {
            // TODO(platform-ui): iOS (Cupertino) UI
            return materialAndroidView;
          }
          // Material Android UI
          return materialAndroidView;
        },
      ),
    );
  }

  Widget _buildWebHydrationPlaceholder(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final layout = context.select<AppLayoutCubit, AppLayoutState>((cubit) => cubit.state);

    return ColoredBox(
      color: colorScheme.surfaceContainerLow,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: layout.width),
            child: ListView(
              padding: EdgeInsets.all(layout.screenEdgePadding),
              children: [
                ShimeringPlaceHolderDriver(
                  width: double.infinity,
                  height: layout.width * 0.55,
                  cornerRadius: layout.cornerRadius,
                  color: colorScheme.surfaceContainerHigh,
                ),
                const SizedBox(height: 16),
                ShimeringPlaceHolderDriver(
                  width: double.infinity,
                  height: 24,
                  cornerRadius: layout.cornerRadius / 2,
                  color: colorScheme.surfaceContainerHigh,
                ),
                const SizedBox(height: 12),
                ShimeringPlaceHolderDriver(
                  width: double.infinity,
                  height: 120,
                  cornerRadius: layout.cornerRadius,
                  color: colorScheme.surfaceContainerHigh,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
