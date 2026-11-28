import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/crab_order_model.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/material/material_skeleton_order_placeholder.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/material/order_card/material_order_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MaterialSearchedOrdersPage extends StatelessWidget {
  final OrdersViewLayout layout;
  final Function(String) onSupportSendMessagePressed;
  final Function(DateTime?, DateTime?, String?) onLoadMoreSearchedOrders;
  final Function(CrabOrder) onOpenCardDetails;
  const MaterialSearchedOrdersPage({
    super.key,
    required this.layout,
    required this.onSupportSendMessagePressed,
    required this.onLoadMoreSearchedOrders,
    required this.onOpenCardDetails,
  });

  @override
  Widget build(BuildContext context) {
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
                  padding: EdgeInsets.only(
                    top: layout.searchedListTopPadding,
                  ),
                  sliver: Builder(
                    builder: (context) {
                      final crabOrders = context.select<OrdersViewCubit, List<CrabOrder>>(
                        (cubit) => cubit.state.crabSearchedOrders ?? [],
                      );

                      return crabOrders.isEmpty
                          ? SliverToBoxAdapter(
                              child: MaterialSkeletonOrderPlaceHolder(layout: layout),
                            )
                          : SliverList.builder(
                              itemCount: crabOrders.length,
                              itemBuilder: (context, index) {
                                return MaterialOrderCard(
                                  layout: layout,
                                  crabOrder: crabOrders[index],
                                  onSupportSendMessagePressed: (message) => onSupportSendMessagePressed(message),
                                  onOrederCardPressed: () => onOpenCardDetails(crabOrders[index]),
                                );
                              },
                            );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: Builder(
                    builder: (context) {
                      final isLoadingMore = context.select<OrdersViewCubit, bool>(
                        (cubit) => cubit.state.isLoadingMore,
                      );
                      return Padding(
                        padding: layout.loadMoreSectionPadding,
                        child: SizedBox.shrink(
                          child: isLoadingMore ? CircularProgressIndicator() : Text(context.l10n.yourSearchedOrders),
                        ),
                      );
                    },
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
