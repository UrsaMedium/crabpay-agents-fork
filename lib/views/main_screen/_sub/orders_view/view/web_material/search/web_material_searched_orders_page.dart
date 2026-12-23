import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/crab_order_model.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/web_material/order_card/web_material_order_card.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/web_material/web_material_skeleton_order_placeholder.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialSearchedOrdersPage extends StatelessWidget {
  final OrdersViewLayout layout;
  final Function(String) onSupportSendMessagePressed;
  final Function(DateTime?, DateTime?, String?) onLoadMoreSearchedOrders;
  final Function(CrabOrder) onOpenCardDetails;

  const WebMaterialSearchedOrdersPage({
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
                  padding: EdgeInsets.only(top: layout.searchedListTopPadding),
                  sliver: Builder(
                    builder: (context) {
                      final crabOrders = context.select<OrdersViewCubit, List<CrabOrder>>(
                        (cubit) => cubit.state.crabSearchedOrders ?? const <CrabOrder>[],
                      );
                      final isLoadingMore = context.select<OrdersViewCubit, bool>(
                        (cubit) => cubit.state.isLoadingMore,
                      );
                      final fromDate = context.select<OrdersViewCubit, DateTime?>(
                        (cubit) => cubit.state.fromDate,
                      );
                      final toDate = context.select<OrdersViewCubit, DateTime?>(
                        (cubit) => cubit.state.toDate,
                      );

                      if (crabOrders.isNotEmpty) {
                        return SliverList.builder(
                          itemCount: crabOrders.length,
                          itemBuilder: (context, index) {
                            final order = crabOrders[index];
                            return WebMaterialOrderCard(
                              layout: layout,
                              crabOrder: order,
                              onSupportSendMessagePressed: onSupportSendMessagePressed,
                              onOrederCardPressed: () => onOpenCardDetails(order),
                            );
                          },
                        );
                      }

                      if (isLoadingMore) {
                        return SliverToBoxAdapter(
                          child: WebMaterialSkeletonOrderPlaceHolder(layout: layout),
                        );
                      }

                      final hasSelectedDateRange = fromDate != null && toDate != null;
                      return SliverToBoxAdapter(
                        child: _WebMaterialSearchedOrdersEmptyState(
                          layout: layout,
                          message: hasSelectedDateRange ? context.l10n.noData : context.l10n.yourSearchedOrders,
                          icon: hasSelectedDateRange ? Icons.search_off_rounded : Icons.date_range_rounded,
                        ),
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: Builder(
                    builder: (context) {
                      final crabOrders = context.select<OrdersViewCubit, List<CrabOrder>>(
                        (cubit) => cubit.state.crabSearchedOrders ?? const <CrabOrder>[],
                      );
                      if (crabOrders.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      final isLoadingMore = context.select<OrdersViewCubit, bool>(
                        (cubit) => cubit.state.isLoadingMore,
                      );
                      final hasMore = context.select<OrdersViewCubit, bool>(
                        (cubit) => cubit.state.hasMoreSearchedOrders,
                      );
                      final fromDate = context.select<OrdersViewCubit, DateTime?>(
                        (cubit) => cubit.state.fromDate,
                      );
                      final toDate = context.select<OrdersViewCubit, DateTime?>(
                        (cubit) => cubit.state.toDate,
                      );

                      return Padding(
                        padding: layout.loadMoreSectionPadding,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(64, layout.minTapTargetSize),
                            textStyle: TextStyle(fontSize: layout.bodyFontSize),
                          ),
                          onPressed: (hasMore && !isLoadingMore)
                              ? () => onLoadMoreSearchedOrders(fromDate, toDate, null)
                              : null,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WebMaterialSearchedOrdersEmptyState extends StatelessWidget {
  final OrdersViewLayout layout;
  final String message;
  final IconData icon;

  const _WebMaterialSearchedOrdersEmptyState({
    required this.layout,
    required this.message,
    required this.icon,
  });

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
              icon,
              size: layout.appBarIconSize * 1.5,
              color: colorScheme.onSurfaceVariant,
            ),
            Text(
              message,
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
