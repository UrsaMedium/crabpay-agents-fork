import 'dart:math' as math;

import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/driver/store_search_bar_cubit.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialStoreSearchBarView extends StatefulWidget {
  final TextEditingController controller;
  final List<Product> products;
  final StoreSearchBarLayout layout;
  final bool isSearchOpen;
  final VoidCallback onOpenSearch;
  final VoidCallback onCloseSearch;
  final VoidCallback onClear;
  final ValueChanged<String> onSubmitted;
  final Function(Product, String) onProductSelected;

  const WebMaterialStoreSearchBarView({
    super.key,
    required this.controller,
    required this.products,
    required this.layout,
    required this.isSearchOpen,
    required this.onOpenSearch,
    required this.onCloseSearch,
    required this.onClear,
    required this.onSubmitted,
    required this.onProductSelected,
  });

  @override
  State<WebMaterialStoreSearchBarView> createState() => _WebMaterialStoreSearchBarViewState();
}

class _WebMaterialStoreSearchBarViewState extends State<WebMaterialStoreSearchBarView> {
  late final SearchController _materialSearchController;
  bool _suppressCloseCallback = false;
  bool _hasPendingOpenView = false;

  @override
  void initState() {
    super.initState();
    _materialSearchController = SearchController()
      ..text = widget.controller.text
      ..addListener(_syncToWidgetController);
    widget.controller.addListener(_syncFromWidgetController);
    if (widget.isSearchOpen) {
      _hasPendingOpenView = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _openSearchViewIfNeeded());
    }
  }

  void _syncToWidgetController() {
    if (widget.controller.text != _materialSearchController.text) {
      widget.controller.text = _materialSearchController.text;
    }
  }

  void _syncFromWidgetController() {
    if (_materialSearchController.text != widget.controller.text) {
      _materialSearchController.text = widget.controller.text;
    }
  }

  @override
  void didUpdateWidget(covariant WebMaterialStoreSearchBarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_syncFromWidgetController);
      widget.controller.addListener(_syncFromWidgetController);
    }
    if (widget.controller.text != _materialSearchController.text) {
      _materialSearchController.text = widget.controller.text;
    }
    if (widget.isSearchOpen && !oldWidget.isSearchOpen) {
      _hasPendingOpenView = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (MediaQuery.disableAnimationsOf(context)) {
          _openSearchViewIfNeeded();
        }
      });
    } else if (!widget.isSearchOpen && oldWidget.isSearchOpen) {
      _hasPendingOpenView = false;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncFromWidgetController);
    _materialSearchController.removeListener(_syncToWidgetController);
    _materialSearchController.dispose();
    super.dispose();
  }

  void _openSearchViewIfNeeded() {
    if (!mounted || !_hasPendingOpenView || !widget.isSearchOpen) return;
    _hasPendingOpenView = false;
    if (_materialSearchController.isAttached && !_materialSearchController.isOpen) {
      _materialSearchController.openView();
    }
  }

  bool _isUserInputEmpty() => widget.controller.text.isEmpty;

  void _handleClear() {
    _materialSearchController.clear();
    widget.onClear();
  }

  void _handleClose() {
    _hasPendingOpenView = false;
    if (_materialSearchController.isOpen) {
      _suppressCloseCallback = true;
      try {
        _materialSearchController.closeView('');
      } finally {
        _suppressCloseCallback = false;
      }
    }
    _materialSearchController.clear();
    widget.onCloseSearch();
  }

  void _handleSearchViewClosed() {
    if (_suppressCloseCallback || !widget.isSearchOpen) return;
    _hasPendingOpenView = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.isSearchOpen) return;
      _materialSearchController.clear();
      widget.onCloseSearch();
    });
  }

  void _handleSubmitted(String value) {
    _hasPendingOpenView = false;
    if (_materialSearchController.isOpen) {
      _suppressCloseCallback = true;
      try {
        _materialSearchController.closeView(value);
      } finally {
        _suppressCloseCallback = false;
      }
    }
    widget.onSubmitted(value);
  }

  void _handleProductSelected(Product product, int index) {
    _hasPendingOpenView = false;
    if (_materialSearchController.isOpen) {
      _suppressCloseCallback = true;
      try {
        _materialSearchController.closeView(product.name);
      } finally {
        _suppressCloseCallback = false;
      }
    }
    widget.onProductSelected(product, '${product.id}-store-search-$index');
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final sizeDuration = disableAnimations ? Duration.zero : const Duration(milliseconds: 400);
    final switchDuration = disableAnimations ? Duration.zero : const Duration(milliseconds: 150);

    return AnimatedSize(
      onEnd: _openSearchViewIfNeeded,
      duration: sizeDuration,
      curve: Curves.linearToEaseOut,
      child: AnimatedSwitcher(
        duration: switchDuration,
        layoutBuilder: (currentChild, previousChildren) => Stack(
          alignment: .topRight,
          children: [
            ...previousChildren,
            ?currentChild,
          ],
        ),
        child: widget.isSearchOpen
            ? KeyedSubtree(
                key: const ValueKey('expanded'),
                child: _expandedSearchBar(context),
              )
            : KeyedSubtree(
                key: const ValueKey('collapsed'),
                child: _collapsedSearchBar(context),
              ),
      ),
    );
  }

  Widget _collapsedSearchBar(BuildContext context) {
    final borderRadius = BorderRadius.circular(widget.layout.barCornerRadius);
    final minTapExtent = math.max(widget.layout.barHeight, kMinInteractiveDimension);
    final actionMinWidth = math.max(widget.layout.searchIconMinWidth, kMinInteractiveDimension);

    return Padding(
      padding: EdgeInsets.only(right: widget.layout.collapsedRightPadding),
      child: Semantics(
        button: true,
        label: context.l10n.search,
        child: FrostedContainer(
          height: widget.layout.barHeight,
          borderRadius: borderRadius,
          color: context.appColorScheme.surfaceContainerHigh,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: widget.onOpenSearch,
              borderRadius: borderRadius,
              mouseCursor: SystemMouseCursors.click,
              child: Row(
                mainAxisSize: .min,
                children: [
                  Padding(
                    padding: EdgeInsets.only(right: widget.layout.collapsedTextRightPadding),
                    child: Container(
                      margin: .only(left: widget.layout.collapsedTextLeftMargin),
                      constraints: BoxConstraints(
                        maxWidth: widget.layout.collapsedTextMaxWidth,
                      ),
                      child: Text(
                        _isUserInputEmpty() ? context.l10n.search : widget.controller.text,
                        maxLines: 1,
                        overflow: .ellipsis,
                        style: TextStyle(
                          fontWeight: .w500,
                          fontSize: widget.layout.textFontSize,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: _isUserInputEmpty() ? context.l10n.search : context.l10n.clearSearch,
                    onPressed: _isUserInputEmpty() ? widget.onOpenSearch : _handleClear,
                    icon: Icon(
                      _isUserInputEmpty() ? Icons.search_rounded : Icons.clear_rounded,
                    ),
                    iconSize: widget.layout.searchIconSize,
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(
                      minWidth: actionMinWidth,
                      minHeight: minTapExtent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCloseButton(BuildContext context, double minExtent) {
    return IconButton(
      tooltip: context.l10n.close,
      onPressed: _handleClose,
      icon: const Icon(Icons.close_rounded),
      iconSize: widget.layout.searchIconSize,
      padding: EdgeInsets.zero,
      constraints: BoxConstraints(minWidth: minExtent, minHeight: minExtent),
    );
  }

  List<Widget> _buildTrailingActions(BuildContext context, double minExtent) {
    return [
      ListenableBuilder(
        listenable: _materialSearchController,
        builder: (context, _) {
          if (_materialSearchController.text.isEmpty) {
            return const SizedBox.shrink();
          }
          return IconButton(
            tooltip: context.l10n.clearSearch,
            onPressed: _handleClear,
            icon: const Icon(Icons.clear_rounded),
            iconSize: widget.layout.searchIconSize,
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(minWidth: minExtent, minHeight: minExtent),
          );
        },
      ),
      IconButton(
        tooltip: context.l10n.search,
        onPressed: () => _handleSubmitted(_materialSearchController.text),
        icon: const Icon(Icons.search_rounded),
        iconSize: widget.layout.searchIconSize,
        padding: EdgeInsets.zero,
        constraints: BoxConstraints(minWidth: minExtent, minHeight: minExtent),
      ),
    ];
  }

  Widget _expandedSearchBar(BuildContext context) {
    const double transparencyLevel = 0.96;
    final double minTapExtent = math.max(widget.layout.barHeight, kMinInteractiveDimension);
    final surfaceColor = context.appColorScheme.surfaceContainerHigh.withValues(alpha: transparencyLevel);
    final textStyle = TextStyle(fontSize: widget.layout.textFontSize);
    final closeButton = _buildCloseButton(context, minTapExtent);
    final trailingActions = _buildTrailingActions(context, minTapExtent);

    return Padding(
      padding: EdgeInsets.only(right: widget.layout.expandedRightPadding),
      child: Container(
        width: widget.layout.expandedWidth,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(widget.layout.barCornerRadius)),
        child: SearchAnchor.bar(
          searchController: _materialSearchController,
          barLeading: closeButton,
          barTrailing: trailingActions,
          barHintText: context.l10n.searchProductsHint,
          viewLeading: closeButton,
          viewTrailing: trailingActions,
          viewHintText: context.l10n.searchProductsHint,
          viewHeaderHeight: minTapExtent,
          textInputAction: TextInputAction.search,
          barTextStyle: WidgetStatePropertyAll(textStyle),
          barHintStyle: WidgetStatePropertyAll(textStyle),
          viewHeaderTextStyle: textStyle,
          viewHeaderHintStyle: textStyle,
          onClose: _handleSearchViewClosed,
          onSubmitted: _handleSubmitted,
          suggestionsBuilder: (context, controller) {
            final query = controller.text.toLowerCase().trim();
            final matches = widget.products.where((option) => option.name.toLowerCase().contains(query)).toList();

            if (matches.isEmpty) {
              return [
                ListTile(
                  enabled: false,
                  minTileHeight: kMinInteractiveDimension,
                  title: Center(
                    child: Text(
                      context.l10n.noData,
                      style: textStyle.copyWith(color: context.appColorScheme.onSurfaceVariant),
                    ),
                  ),
                ),
              ];
            }

            return matches.map((option) {
              final index = widget.products.indexOf(option);
              return ListTile(
                minTileHeight: kMinInteractiveDimension,
                title: Text(
                  option.name,
                  maxLines: 2,
                  overflow: .ellipsis,
                  style: textStyle,
                ),
                onTap: () => _handleProductSelected(option, index),
              );
            }).toList();
          },
          isFullScreen: false,
          shrinkWrap: true,
          dividerColor: Colors.transparent,
          barBackgroundColor: WidgetStateProperty.all(surfaceColor),
          viewBackgroundColor: surfaceColor,
          viewConstraints: BoxConstraints(
            maxWidth: widget.layout.expandedWidth,
            maxHeight: widget.layout.suggestionsMaxHeight,
          ),
        ),
      ),
    );
  }
}
