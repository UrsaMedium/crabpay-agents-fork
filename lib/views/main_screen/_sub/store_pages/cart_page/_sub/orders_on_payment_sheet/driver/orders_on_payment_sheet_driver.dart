import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/cart_bloc/cart_bloc.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/cart_bloc/cart_bloc_event.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/pending_order_model.dart';
import 'package:crabpay/core/backend/pyament_services/payment_bloc/payment_bloc.dart';
import 'package:crabpay/core/backend/pyament_services/payment_bloc/payment_event.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_dialogs.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/view/material/material_orders_on_payment_sheet.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/view/web_material/web_material_orders_on_payment_sheet.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class OrdersOnPaymentSheetDriver extends StatefulWidget {
  const OrdersOnPaymentSheetDriver({super.key});

  @override
  State<OrdersOnPaymentSheetDriver> createState() => _OrdersOnPaymentSheetDriverState();
}

class _OrdersOnPaymentSheetDriverState extends State<OrdersOnPaymentSheetDriver> {
  late final OrdersOnPaymentSheetCubit _sheetCubit;

  @override
  void initState() {
    _sheetCubit = OrdersOnPaymentSheetCubit(
      layoutCubit: context.read<AppLayoutCubit>(),
    );
    super.initState();
  }

  @override
  void dispose() {
    _sheetCubit.close();
    super.dispose();
  }

  void _onPaymentLinkPressed(BuildContext context, String? link) {
    if (link != null) {
      context.read<PaymentBloc>().add(PaymentEventReturnToProvider(link: link));
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.cart.path);
      }
    }
  }

  void _onOrderDetailsPressed(
    BuildContext context,
    List<Product> products,
    PendingOrder order,
    OrdersOnPaymentSheetLayout layout,
  ) async {
    await showPendingOrderDetailsDialog(
      context: context,
      order: order,
      products: products,
      layout: layout,
    );
  }

  void _onOrderDelete(BuildContext context, PendingOrder order) async {
    context.read<CartBloc>().add(CartEventDeleteOrder(userId: context.read<AuthBloc>().state.currentUser.id, order: order));
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.cart.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingOrders = context.select<CartBloc, List<PendingOrder>>(
      (bloc) => bloc.state.pendingOrders ?? [],
    );
    return BlocProvider.value(
      value: _sheetCubit,
      child: Builder(
        builder: (context) {
          final layout = context.select<OrdersOnPaymentSheetCubit, OrdersOnPaymentSheetLayout>(
            (cubit) => cubit.state.layout,
          );
          if (kIsWeb) {
            return WebMaterialOrdersOnPaymentSheet(
              layout: layout,
              orders: pendingOrders,
              onPaymentLinkPressed: (paymentLink) => _onPaymentLinkPressed(context, paymentLink),
              onOrderDetailsPressed: (order) => _onOrderDetailsPressed(
                context,
                context.read<DatabaseBloc>().state.products ?? [],
                order,
                layout,
              ),
              onOrderDeletePressed: (order) => _onOrderDelete(context, order),
            );
          }
          final materialAndroidView = MaterialOrdersOnPaymentSheet(
            layout: layout,
            orders: pendingOrders,
            onPaymentLinkPressed: (paymentLink) => _onPaymentLinkPressed(context, paymentLink),
            onOrderDetailsPressed: (order) => _onOrderDetailsPressed(
              context,
              context.read<DatabaseBloc>().state.products ?? [],
              order,
              layout,
            ),
            onOrderDeletePressed: (order) => _onOrderDelete(context, order),
          );

          if (defaultTargetPlatform == TargetPlatform.iOS) {
            // TODO(platform-ui): iOS (Cupertino) UI
            return materialAndroidView;
          }
          // Material Android UI
          return materialAndroidView;
        },
      ),
    );
  }
}
