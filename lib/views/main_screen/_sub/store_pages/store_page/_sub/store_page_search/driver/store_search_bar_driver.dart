import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/utilities.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/driver/store_search_bar_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/view/material_store_search_bar_view.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/view/web_material/web_material_store_search_bar_view.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keyboard_detection/keyboard_detection.dart';

class StoreSearchBarDriver extends StatefulWidget {
  final List<Product> products;
  final Function(List<Product>) onSearchSubmitedCallBack;
  const StoreSearchBarDriver({
    super.key,
    required this.products,
    required this.onSearchSubmitedCallBack,
  });

  @override
  State<StoreSearchBarDriver> createState() => _StoreSearchBarDriverState();
}

class _StoreSearchBarDriverState extends State<StoreSearchBarDriver> {
  KeyboardDetectionController? _keyboardDetectionController;
  late final TextEditingController _universalController;
  late final StoreSearchBarCubit _searchBarCubit;
  KeyboardState _keyboardState = KeyboardState.hidden;
  bool _keyBoardEventCanBeTriggered = false;
  bool _isSearchOpen = false;

  @override
  void initState() {
    _universalController = TextEditingController();
    _searchBarCubit = StoreSearchBarCubit(layoutCubit: context.read<AppLayoutCubit>());
    if (!kIsWeb) {
      _keyboardDetectionController = KeyboardDetectionController(
        onChanged: (state) => _keyboardState = state,
      );

      _keyboardDetectionController!.registerCallback((state) {
        if (_keyBoardEventCanBeTriggered && _keyboardState == KeyboardState.hiding) {
          _onCloseSearch();
        }
        return true;
      });
    }
    super.initState();
  }

  void _onCloseSearch() {
    _keyBoardEventCanBeTriggered = false;
    _universalController.clear();
    if (!mounted) return;
    setState(() {
      _isSearchOpen = false;
    });
    widget.onSearchSubmitedCallBack([]);
  }

  @override
  void dispose() {
    _universalController.dispose();
    _searchBarCubit.close();
    super.dispose();
  }

  void _onOpenSearch() {
    _keyBoardEventCanBeTriggered = true;
    setState(() {
      _isSearchOpen = true;
    });
  }

  void _onClear() {
    setState(() {
      _universalController.clear();
      widget.onSearchSubmitedCallBack([]);
    });
  }

  void _onSubmitted(String query) {
    _keyBoardEventCanBeTriggered = false;
    setState(() {
      _isSearchOpen = false;
    });
    final filtered = widget.products
        .where(
          (product) => product.name.toLowerCase().contains(query.toLowerCase().trim()),
        )
        .toList();
    widget.onSearchSubmitedCallBack(filtered);
  }

  void _onProductSelected(BuildContext context, Product product, String tag) {
    _keyBoardEventCanBeTriggered = false;
    _universalController.clear();
    setState(() {
      _isSearchOpen = false;
    });
    globalOpenProductCardCallBack(
      context: context,
      productId: product.id,
      tag: tag,
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboardDetectionController = _keyboardDetectionController;
    final Widget picker = Builder(
      builder: (context) {
        final layout = context.select<StoreSearchBarCubit, StoreSearchBarLayout>(
          (cubit) => cubit.state.layout,
        );

        if (kIsWeb) {
          return WebMaterialStoreSearchBarView(
            controller: _universalController,
            products: widget.products,
            layout: layout,
            isSearchOpen: _isSearchOpen,
            onOpenSearch: _onOpenSearch,
            onCloseSearch: _onCloseSearch,
            onClear: _onClear,
            onSubmitted: _onSubmitted,
            onProductSelected: (product, tag) => _onProductSelected(context, product, tag),
          );
        }
        final materialAndroidView = MaterialStoreSearchBarView(
          controller: _universalController,
          products: widget.products,
          layout: layout,
          isSearchOpen: _isSearchOpen,
          onOpenSearch: _onOpenSearch,
          onClear: _onClear,
          onSubmitted: _onSubmitted,
          onProductSelected: (product, tag) => _onProductSelected(context, product, tag),
        );
        if (defaultTargetPlatform == TargetPlatform.iOS) {
          // TODO(platform-ui): iOS (Cupertino) UI
          return materialAndroidView;
        }
        // Material Android UI
        return materialAndroidView;
      },
    );

    return BlocProvider.value(
      value: _searchBarCubit,
      child: keyboardDetectionController == null
          ? picker
          : KeyboardDetection(
              controller: keyboardDetectionController,
              child: picker,
            ),
    );
  }
}
