import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/crab_order_model.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/web_material/order_card/web_material_order_card.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/web_material/web_material_skeleton_order_placeholder.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialDeliveredOrdersPage extends StatefulWidget {
  final OrdersViewLayout layout;
  final VoidCallback onLoadMoreDeliveredOrders;
  final Function(String) onSupportSendMessagePressed;
  final Function(CrabOrder) onOpenCardDetails;

  const WebMaterialDeliveredOrdersPage({
    super.key,
    required this.layout,
    required this.onLoadMoreDeliveredOrders,
    required this.onSupportSendMessagePressed,
    required this.onOpenCardDetails,
  });

  @override
  State<WebMaterialDeliveredOrdersPage> createState() => _WebMaterialDeliveredOrdersPageState();
}

class _WebMaterialDeliveredOrdersPageState extends State<WebMaterialDeliveredOrdersPage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final layout = widget.layout;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: layout.width),
          child: Padding(
            padding: layout.pageHorizontalPadding,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.only(top: layout.deliveryListTopPadding),
                  sliver: Builder(
                    builder: (context) {
                      final crabOrders = context.select<OrdersViewCubit, List<CrabOrder>?>(
                        (cubit) => cubit.state.crabDeliveredOrders,
                      );

                      if (crabOrders == null) {
                        return SliverToBoxAdapter(
                          child: WebMaterialSkeletonOrderPlaceHolder(layout: layout),
                        );
                      }

                      if (crabOrders.isEmpty) {
                        return SliverToBoxAdapter(
                          child: _WebMaterialDeliveredOrdersEmptyState(layout: layout),
                        );
                      }

                      return SliverList.builder(
                        itemCount: crabOrders.length,
                        itemBuilder: (context, index) {
                          final order = crabOrders[index];
                          return WebMaterialOrderCard(
                            layout: layout,
                            crabOrder: order,
                            onSupportSendMessagePressed: widget.onSupportSendMessagePressed,
                            onOrederCardPressed: () => widget.onOpenCardDetails(order),
                          );
                        },
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: layout.loadMoreSectionPadding.top * 2),
                    child: Builder(
                      builder: (context) {
                        final crabOrders = context.select<OrdersViewCubit, List<CrabOrder>?>(
                          (cubit) => cubit.state.crabDeliveredOrders,
                        );
                        if (crabOrders == null || crabOrders.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        final isLoadingMore = context.select<OrdersViewCubit, bool>(
                          (cubit) => cubit.state.isLoadingMore,
                        );
                        final hasMore = context.select<OrdersViewCubit, bool>(
                          (cubit) => cubit.state.hasMoreDeliveredOrders,
                        );

                        return Padding(
                          padding: layout.loadMoreSectionPadding,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize: Size(64, layout.minTapTargetSize),
                              textStyle: TextStyle(fontSize: layout.bodyFontSize),
                            ),
                            onPressed: (hasMore && !isLoadingMore) ? widget.onLoadMoreDeliveredOrders : null,
                            child: isLoadingMore
                                ? const SizedBox.square(
                                    dimension: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2.5),
                                  )
                                : Text(hasMore ? context.l10n.loadMore : context.l10n.thatsIt),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WebMaterialDeliveredOrdersEmptyState extends StatelessWidget {
  final OrdersViewLayout layout;

  const _WebMaterialDeliveredOrdersEmptyState({required this.layout});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: layout.cardTopSpacing),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: layout.cardSectionSpacing,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: layout.appBarIconSize * 1.5,
              color: colorScheme.onSurfaceVariant,
            ),
            Text(
              context.l10n.noData,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: layout.bodyFontSize,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
