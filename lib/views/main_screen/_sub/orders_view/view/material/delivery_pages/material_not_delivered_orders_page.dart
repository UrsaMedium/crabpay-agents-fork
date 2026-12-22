import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/crab_order_model.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/material/material_skeleton_order_placeholder.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/material/order_card/material_order_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MaterialNotDeliveredOrdersPage extends StatefulWidget {
  final OrdersViewLayout layout;
  final VoidCallback onLoadMoreNotDeliveredOrders;
  final Function(String) onSupportSendMessagePressed;
  final Function(CrabOrder) onOpenCardDetails;
  const MaterialNotDeliveredOrdersPage({
    super.key,
    required this.layout,
    required this.onLoadMoreNotDeliveredOrders,
    required this.onSupportSendMessagePressed,
    required this.onOpenCardDetails,
  });

  @override
  State<MaterialNotDeliveredOrdersPage> createState() => _MaterialNotDeliveredOrdersPageState();
}

class _MaterialNotDeliveredOrdersPageState extends State<MaterialNotDeliveredOrdersPage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widget.layout.width),
          child: Padding(
            padding: widget.layout.pageHorizontalPadding,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.only(
                    top: widget.layout.deliveryListTopPadding,
                  ),
                  sliver: Builder(
                    builder: (context) {
                      final crabOrders = context.select<OrdersViewCubit, List<CrabOrder>>(
                        (cubit) => cubit.state.crabNotDeliveredOrders ?? [],
                      );

                      return crabOrders.isEmpty
                          ? SliverToBoxAdapter(
                              child: MaterialSkeletonOrderPlaceHolder(layout: widget.layout),
                            )
                          : SliverList.builder(
                              itemCount: crabOrders.length,
                              itemBuilder: (context, index) {
                                return MaterialOrderCard(
                                  layout: widget.layout,
                                  crabOrder: crabOrders[index],
                                  onSupportSendMessagePressed: (message) => widget.onSupportSendMessagePressed(message),
                                  onOrederCardPressed: () => widget.onOpenCardDetails(crabOrders[index]),
                                );
                              },
                            );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: .only(top: widget.layout.loadMoreSectionPadding.top * 2),
                    child: Builder(
                      builder: (context) {
                        final isLoadingMore = context.select<OrdersViewCubit, bool>(
                          (cubit) => cubit.state.isLoadingMore,
                        );
                        final hasMore = context.select<OrdersViewCubit, bool>(
                          (cubit) => cubit.state.hasMoreNotDeliveredOrders,
                        );
                        return Padding(
                          padding: widget.layout.loadMoreSectionPadding,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize: Size(64, widget.layout.minTapTargetSize),
                              textStyle: TextStyle(fontSize: widget.layout.bodyFontSize),
                            ),
                            onPressed: hasMore ? widget.onLoadMoreNotDeliveredOrders : null,
                            child: isLoadingMore
                                ? CircularProgressIndicator()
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
