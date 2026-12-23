import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/crab_order_model.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/web_material/order_card/web_material_order_card.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/web_material/web_material_skeleton_order_placeholder.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialNotDeliveredOrdersPage extends StatefulWidget {
  final OrdersViewLayout layout;
  final VoidCallback onLoadMoreNotDeliveredOrders;
  final Function(String) onSupportSendMessagePressed;
  final Function(CrabOrder) onOpenCardDetails;

  const WebMaterialNotDeliveredOrdersPage({
    super.key,
    required this.layout,
    required this.onLoadMoreNotDeliveredOrders,
    required this.onSupportSendMessagePressed,
    required this.onOpenCardDetails,
  });

  @override
  State<WebMaterialNotDeliveredOrdersPage> createState() => _WebMaterialNotDeliveredOrdersPageState();
}

class _WebMaterialNotDeliveredOrdersPageState extends State<WebMaterialNotDeliveredOrdersPage>
    with AutomaticKeepAliveClientMixin {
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
                      final crabOrders = context.select<OrdersViewCubit, List<CrabOrder>>(
                        (cubit) => cubit.state.crabNotDeliveredOrders ?? const <CrabOrder>[],
                      );

                      if (crabOrders.isEmpty) {
                        return SliverToBoxAdapter(
                          child: WebMaterialSkeletonOrderPlaceHolder(layout: layout),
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
                          (cubit) => cubit.state.crabNotDeliveredOrders,
                        );
                        if (crabOrders == null || crabOrders.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        final isLoadingMore = context.select<OrdersViewCubit, bool>(
                          (cubit) => cubit.state.isLoadingMore,
                        );
                        final hasMore = context.select<OrdersViewCubit, bool>(
                          (cubit) => cubit.state.hasMoreNotDeliveredOrders,
                        );

                        return Padding(
                          padding: layout.loadMoreSectionPadding,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize: Size(64, layout.minTapTargetSize),
                              textStyle: TextStyle(fontSize: layout.bodyFontSize),
                            ),
                            onPressed: (hasMore && !isLoadingMore) ? widget.onLoadMoreNotDeliveredOrders : null,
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
