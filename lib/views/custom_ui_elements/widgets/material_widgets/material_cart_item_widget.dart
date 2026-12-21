import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_event.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/cart_item_model.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/drivers/cart_item_widget_cubit.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/material_shimering_place_holder.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/cart_page/driver/cart_page_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartItemWidgetDriver extends StatefulWidget {
  final Function(CartItem) onACartItemDelete;
  final Product product;
  final CartItem cartItem;
  const CartItemWidgetDriver({
    super.key,
    required this.onACartItemDelete,
    required this.product,
    required this.cartItem,
  });

  @override
  State<CartItemWidgetDriver> createState() => _CartItemWidgetDriverState();
}

class _CartItemWidgetDriverState extends State<CartItemWidgetDriver> {
  late final CartItemWidgetCubit _cartItemWidgetCubit;
  bool _isExpanded = false;
  String details = '';

  String _buildDetails(CartItem item) {
    final buffer = StringBuffer();
    for (final key in item.purchaseData.keys) {
      buffer.writeln('$key: ${item.purchaseData[key]}');
    }
    return buffer.toString().trimRight();
  }

  void _requestTintIfNeeded() {
    final cached = context.read<DatabaseBloc>().state.cachedProductImageDominantColor?[widget.product.id];
    if (cached == null) {
      context.read<DatabaseBloc>().add(
        DatabaseEventGetProductCardTintColor(product: widget.product),
      );
    }
  }

  @override
  void initState() {
    _cartItemWidgetCubit = CartItemWidgetCubit(
      layoutCubit: context.read<AppLayoutCubit>(),
    );
    details = _buildDetails(widget.cartItem);
    _requestTintIfNeeded();
    super.initState();
  }

  @override
  void didUpdateWidget(covariant CartItemWidgetDriver oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cartItem != widget.cartItem) {
      details = _buildDetails(widget.cartItem);
    }
    if (oldWidget.product.id != widget.product.id) {
      _requestTintIfNeeded();
    }
  }

  @override
  void dispose() {
    _cartItemWidgetCubit.close();
    super.dispose();
  }

  void _setExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cartItemWidgetCubit,
      child: Builder(
        builder: (context) {
          final layout = context.select<CartItemWidgetCubit, CartItemWidgetLayout>(
            (cubit) => cubit.state.layout,
          );
          final isBeingDeleted = context.select<CartPageCubit, bool>(
            (cubit) => cubit.state.itemToDelete?.id == widget.cartItem.id,
          );
          final tintValue = context.select<DatabaseBloc, int?>(
            (bloc) => bloc.state.cachedProductImageDominantColor?[widget.product.id],
          );
          final surfaceTintColor = tintValue == null ? null : Color(tintValue);
          return MaterialCartItemWidget(
            cartItem: widget.cartItem,
            isBeingDeleted: isBeingDeleted,
            onACartItemDelete: widget.onACartItemDelete,
            product: widget.product,
            isExpanded: _isExpanded,
            setExpanded: _setExpanded,
            details: details,
            surfaceTintColor: surfaceTintColor,
            layout: layout,
          );
        },
      ),
    );
  }
}

class MaterialCartItemWidget extends StatelessWidget {
  final Function(CartItem) onACartItemDelete;
  final Product product;
  final CartItem cartItem;
  final bool isBeingDeleted;
  final bool isExpanded;
  final VoidCallback setExpanded;
  final String details;
  final Color? surfaceTintColor;
  final CartItemWidgetLayout layout;
  const MaterialCartItemWidget({
    super.key,
    required this.onACartItemDelete,
    required this.product,
    required this.cartItem,
    required this.isBeingDeleted,
    required this.isExpanded,
    required this.setExpanded,
    required this.details,
    this.surfaceTintColor,
    required this.layout,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: layout.horizontalPadding),
      child: Card(
        elevation: 3,
        surfaceTintColor: surfaceTintColor,
        clipBehavior: Clip.antiAlias,
        color: context.appColorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(layout.cornerRadius),
          side: BorderSide(
            color: context.appColorScheme.surfaceContainerHigh,
          ),
        ),
        child: Stack(
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              curve: Curves.easeInOutCubic,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InkWell(
                    onTap: setExpanded,
                    child: Padding(
                      padding: EdgeInsets.all(layout.innerPadding),
                      child: Row(
                        crossAxisAlignment: isExpanded ? .start : .center,
                        children: [
                          Container(
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(layout.imageCornerRadius),
                            ),
                            child: CachedNetworkImage(
                              imageUrl: ImageUrl.productSmall(product.imageUrl),
                              fit: .cover,
                              height: layout.imageSize,
                              width: layout.imageSize,
                              errorWidget: (context, error, stackTrace) => Container(
                                color: context.appColorScheme.onInverseSurface,
                                alignment: Alignment.center,
                                child: Text(context.l10n.emptyKey),
                              ),
                              placeholder: (context, url) => MaterialShimeringPlaceHolder(
                                width: layout.imageSize,
                                height: layout.imageSize,
                                cornerRadius: layout.imageCornerRadius,
                                color: context.appColorScheme.surfaceContainerHigh,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: layout.textPadding,
                              child: Column(
                                crossAxisAlignment: .start,
                                children: [
                                  Text(
                                    product.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: layout.titleFontSize,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    formatRubPrice(cartItem.checkoutPrice),
                                    style: TextStyle(
                                      fontSize: layout.priceFontSize,
                                      color: context.appColorScheme.primary,
                                      fontWeight: .w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            margin: .only(
                              right: layout.deleteButtonRightMargin,
                              top: isExpanded ? layout.deleteButtonExpandedTopMargin : 0,
                            ),
                            height: layout.deleteButtonSize,
                            width: layout.deleteButtonSize,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: context.appColorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(layout.deleteButtonSize),
                            ),
                            child: IconButton(
                              tooltip: context.l10n.deleteItem,
                              iconSize: layout.deleteIconSize,
                              padding: .all(0),
                              onPressed: () => onACartItemDelete(cartItem),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: context.appColorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isExpanded && details.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.fromLTRB(layout.innerPadding, 0, layout.innerPadding, layout.innerPadding),
                      child: SelectableText(
                        details,
                        style: TextStyle(
                          fontSize: layout.priceFontSize,
                          color: context.appColorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (isBeingDeleted)
              Positioned.fill(
                child: FrostedContainer(
                  // Static scrim: never read back the scrolling list mid-frame.
                  highGraphics: false,
                  borderRadius: BorderRadius.circular(layout.cornerRadius),
                  color: context.appColorScheme.surfaceContainer,
                  border: const FrostedBorderStyle.none(),
                  child: AbsorbPointer(
                    absorbing: true,
                    child: Center(
                      child: Text(
                        context.l10n.deleting,
                        style: TextStyle(fontSize: layout.deletingFontSize),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
