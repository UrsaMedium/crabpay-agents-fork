import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_state.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/view/material_store_category_view.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/view/web_material/web_material_store_category_view.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/driver/store_category_cubit.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:keyboard_detection/keyboard_detection.dart';

class StoreCategoryViewDriver extends StatefulWidget {
  static const String routeName = 'category';
  final String tag;
  const StoreCategoryViewDriver({super.key, required this.tag});

  @override
  State<StoreCategoryViewDriver> createState() => _StoreCategoryViewDriverState();
}

class _StoreCategoryViewDriverState extends State<StoreCategoryViewDriver> with SingleTickerProviderStateMixin {
  List<Product> products = [];
  late final StoreCategoryCubit _categoryCubit;
  KeyboardDetectionController? _keyboardDetectionController;
  late final AnimationController _backButtonEntrance;
  List<Product> filteredProducts = [];
  bool _canPop = false;
  bool _isKeyboardVisible = false;
  bool _isHydrating = false;
  bool _hasRedirected = false;

  @override
  void initState() {
    final databaseState = context.read<DatabaseBloc>().state;
    final allProducts = databaseState.products;
    if (allProducts == null) {
      if (kIsWeb && !_isDatabaseLoadFinished(databaseState)) {
        _isHydrating = true;
      } else if (kIsWeb) {
        _redirectToStoreOnce();
      }
    } else {
      _hydrateProducts(allProducts);
    }
    _categoryCubit = StoreCategoryCubit(layoutCubit: context.read<AppLayoutCubit>());
    _backButtonEntrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    if (!kIsWeb) {
      _keyboardDetectionController = KeyboardDetectionController(
        onChanged: (state) {
          final isVisible = state == KeyboardState.visible || state == KeyboardState.visibling;
          if (isVisible == _isKeyboardVisible) return;
          setState(() => _isKeyboardVisible = isVisible);
        },
      );
    }
    super.initState();
  }

  @override
  void dispose() {
    _backButtonEntrance.dispose();
    _categoryCubit.close();
    super.dispose();
  }

  bool _isDatabaseLoadFinished(DatabaseState state) {
    return state.products != null ||
        state.states == DatabaseStates.notInitialized ||
        state.states == DatabaseStates.productsNotFetched ||
        state.states == DatabaseStates.fail;
  }

  void _hydrateProducts(List<Product> allProducts) {
    products = allProducts.where((element) => element.category == widget.tag).toList();
    if (kIsWeb && products.isEmpty) {
      _redirectToStoreOnce();
    }
  }

  void _redirectToStoreOnce() {
    if (_hasRedirected) return;
    _hasRedirected = true;
    _isHydrating = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.go(AppRoutes.store.path);
    });
  }

  void _onDatabaseStateChanged(BuildContext context, DatabaseState state) {
    if (!mounted || !kIsWeb || !_isHydrating) return;
    final allProducts = state.products;
    if (allProducts == null) {
      if (_isDatabaseLoadFinished(state)) {
        _redirectToStoreOnce();
      }
      return;
    }
    _hydrateProducts(allProducts);
    if (products.isEmpty) return;
    setState(() {
      _isHydrating = false;
      filteredProducts = [];
    });
  }

  void _popToStore() {
    _setCanPopState(true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.store.path);
      }
    });
  }

  void _onSearchSubmitedCallBack(List<Product> productsFromSearch) {
    filteredProducts = productsFromSearch;
    setState(() {});
  }

  void _setCanPopState(bool canPop) {
    setState(() {
      _canPop = canPop;
    });
  }

  @override
  Widget build(BuildContext context) {
    final keyboardDetectionController = _keyboardDetectionController;
    final Widget content = BlocListener<DatabaseBloc, DatabaseState>(
      listener: _onDatabaseStateChanged,
      child: PopScope(
        canPop: _canPop,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          _popToStore();
        },
        child: Builder(
          builder: (context) {
            final layout = context.select<StoreCategoryCubit, StoreCategoryLayout>(
              (cubit) => cubit.state.layout,
            );
            final displayedProducts = filteredProducts.isEmpty ? products : filteredProducts;

            if (kIsWeb) {
              if (_hasRedirected) {
                return const SizedBox.shrink();
              }
              if (_isHydrating) {
                return _buildWebHydrationPlaceholder(context, layout);
              }
              return WebMaterialStoreCategoryView(
                isKeyboardVisible: _isKeyboardVisible,
                popToStore: _popToStore,
                setCanPopState: (p0) => _setCanPopState(p0),
                tag: widget.tag,
                layout: layout,
                products: displayedProducts,
                onSearchSubmitedCallBack: (prdcts) => _onSearchSubmitedCallBack(prdcts),
              );
            }

            final materialAndroidView = MaterialStoreCategoryView(
              isKeyboardVisible: _isKeyboardVisible,
              popToStore: _popToStore,
              setCanPopState: (p0) => _setCanPopState(p0),
              tag: widget.tag,
              layout: layout,
              products: displayedProducts,
              onSearchSubmitedCallBack: (prdcts) => _onSearchSubmitedCallBack(prdcts),
            );

            if (defaultTargetPlatform == TargetPlatform.iOS) {
              // TODO(platform-ui): iOS (Cupertino) UI
              return materialAndroidView;
            }
            // Material Android UI
            return materialAndroidView;
          },
        ),
      ),
    );

    return BlocProvider.value(
      value: _categoryCubit,
      child: keyboardDetectionController == null
          ? content
          : KeyboardDetection(
              controller: keyboardDetectionController,
              child: content,
            ),
    );
  }

  Widget _buildWebHydrationPlaceholder(BuildContext context, StoreCategoryLayout layout) {
    final colorScheme = context.appColorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: layout.pageWidth),
        child: ColoredBox(
          color: colorScheme.surface,
          child: SafeArea(
            child: ListView(
              padding: layout.gridPadding,
              children: [
                ShimeringPlaceHolderDriver(
                  width: 160,
                  height: 32,
                  cornerRadius: layout.cardCornerRadius,
                  color: colorScheme.surfaceContainerHigh,
                ),
                SizedBox(height: layout.itemTopSpacing * 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ShimeringPlaceHolderDriver(
                        width: double.infinity,
                        height: 180,
                        cornerRadius: layout.cardCornerRadius,
                        color: colorScheme.surfaceContainerHigh,
                      ),
                    ),
                    SizedBox(width: layout.columnHalfGap),
                    Expanded(
                      child: ShimeringPlaceHolderDriver(
                        width: double.infinity,
                        height: 220,
                        cornerRadius: layout.cardCornerRadius,
                        color: colorScheme.surfaceContainerHigh,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: layout.itemTopSpacing * 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ShimeringPlaceHolderDriver(
                        width: double.infinity,
                        height: 220,
                        cornerRadius: layout.cardCornerRadius,
                        color: colorScheme.surfaceContainerHigh,
                      ),
                    ),
                    SizedBox(width: layout.columnHalfGap),
                    Expanded(
                      child: ShimeringPlaceHolderDriver(
                        width: double.infinity,
                        height: 180,
                        cornerRadius: layout.cardCornerRadius,
                        color: colorScheme.surfaceContainerHigh,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
