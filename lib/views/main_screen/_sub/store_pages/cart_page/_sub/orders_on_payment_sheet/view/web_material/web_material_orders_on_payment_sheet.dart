import 'dart:math' as math;

import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/pending_order_model.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_cubit.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialOrdersOnPaymentSheet extends StatelessWidget {
  final OrdersOnPaymentSheetLayout layout;
  final List<PendingOrder> orders;
  final void Function(String) onPaymentLinkPressed;
  final void Function(PendingOrder) onOrderDetailsPressed;
  final void Function(PendingOrder) onOrderDeletePressed;

  const WebMaterialOrdersOnPaymentSheet({
    super.key,
    required this.layout,
    required this.orders,
    required this.onPaymentLinkPressed,
    required this.onOrderDetailsPressed,
    required this.onOrderDeletePressed,
  });

  @override
  Widget build(BuildContext context) {
    final safeBottom = math.max(
      layout.sheetBottomPadding,
      MediaQuery.paddingOf(context).bottom + layout.orderCardSpacing,
    );

    return Center(
      heightFactor: 1.0,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: layout.sheetWidth),
        child: FrostedContainer(
          highGraphics: false,
          width: double.infinity,
          borderRadius: BorderRadius.vertical(top: Radius.circular(layout.sheetCornerRadius)),
          color: context.appColorScheme.surfaceContainer,
          border: const FrostedBorderStyle.none(),
          padding: EdgeInsets.only(bottom: safeBottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: layout.headerPadding,
                child: Container(
                  constraints: BoxConstraints(minHeight: layout.headerHeight),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(layout.headerCornerRadius),
                    color: context.appColorScheme.secondary,
                  ),
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: layout.orderCardPadding.left),
                      child: Text(
                        orders.isEmpty ? context.l10n.howDidYouGEtHere : context.l10n.waitingYourPayment,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: context.appColorScheme.onSecondary,
                          fontSize: layout.headerFontSize,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (orders.isEmpty)
                SizedBox(height: layout.orderCardSpacing)
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.only(bottom: layout.orderCardSpacing),
                    itemCount: orders.length,
                    itemBuilder: (context, index) => _WebPendingOrderCard(
                      order: orders[index],
                      layout: layout,
                      onPaymentLinkPressed: onPaymentLinkPressed,
                      onDetailsPressed: onOrderDetailsPressed,
                      onOrderDeletePressed: onOrderDeletePressed,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WebPendingOrderCard extends StatelessWidget {
  final PendingOrder order;
  final OrdersOnPaymentSheetLayout layout;
  final void Function(String) onPaymentLinkPressed;
  final void Function(PendingOrder) onDetailsPressed;
  final void Function(PendingOrder) onOrderDeletePressed;

  const _WebPendingOrderCard({
    required this.order,
    required this.layout,
    required this.onPaymentLinkPressed,
    required this.onDetailsPressed,
    required this.onOrderDeletePressed,
  });

  @override
  Widget build(BuildContext context) {
    final minActionSize = math.max(48.0, layout.actionButtonSize);
    final info = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: layout.orderCardSpacing,
      children: [
        Text(
          '${context.l10n.order}: ${_shortPaymentId(order.paymentId)}',
          style: TextStyle(
            color: context.appColorScheme.onSurface,
            fontSize: layout.orderCardFontSize,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          '${context.l10n.total}: ${order.totalPrice}',
          style: TextStyle(
            color: context.appColorScheme.onSurface,
            fontSize: layout.orderCardFontSize,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );

    final actions = Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: layout.orderActionGap,
      runSpacing: layout.orderActionGap,
      children: [
        Tooltip(
          message: context.l10n.delete,
          child: ElevatedButton(
            onPressed: () => onOrderDeletePressed(order),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(minActionSize, minActionSize),
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.padded,
            ),
            child: const Icon(Icons.delete_forever_rounded),
          ),
        ),
        Tooltip(
          message: context.l10n.products,
          child: ElevatedButton(
            onPressed: () => onDetailsPressed(order),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(minActionSize, minActionSize),
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.padded,
            ),
            child: const Icon(Icons.more_horiz_rounded),
          ),
        ),
        ElevatedButton(
          onPressed: () => onPaymentLinkPressed(order.paymentLink),
          style: ElevatedButton.styleFrom(
            backgroundColor: context.appColorScheme.primary,
            foregroundColor: context.appColorScheme.onPrimary,
            minimumSize: Size(minActionSize, minActionSize),
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
          child: Text(
            context.l10n.pay,
            style: TextStyle(
              fontSize: layout.actionButtonFontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );

    return Container(
      margin: layout.orderCardMargin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(layout.orderCardCornerRadius),
        color: context.appColorScheme.surfaceContainerHighest,
      ),
      child: Padding(
        padding: layout.orderCardPadding,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 340) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: layout.orderCardSpacing,
                children: [
                  info,
                  Align(alignment: Alignment.centerRight, child: actions),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: info),
                SizedBox(width: layout.orderActionGap),
                actions,
              ],
            );
          },
        ),
      ),
    );
  }
}

String _shortPaymentId(String paymentId) {
  return paymentId.length > 7 ? paymentId.substring(0, 7) : paymentId;
}
