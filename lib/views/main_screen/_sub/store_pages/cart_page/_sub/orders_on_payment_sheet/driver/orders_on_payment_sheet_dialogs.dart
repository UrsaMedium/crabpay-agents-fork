import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/pending_order_model.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/view/material/material_orders_on_payment_sheet.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/view/web_material/web_material_orders_on_payment_sheet_dialogs.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';

Future<void> showPendingOrderDetailsDialog({
  required BuildContext context,
  required PendingOrder order,
  required List<Product> products,
  required OrdersOnPaymentSheetLayout layout,
}) {
  if (kIsWeb) {
    return showWebMaterialPendingOrderDetailsDialog(
      context: context,
      order: order,
      products: products,
      layout: layout,
    );
  }
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    // TODO(platform-ui): iOS (Cupertino) UI
    return showMaterialPendingOrderDetailsDialog(
      context: context,
      order: order,
      products: products,
      layout: layout,
    );
  }
  // Material Android UI
  return showMaterialPendingOrderDetailsDialog(
    context: context,
    order: order,
    products: products,
    layout: layout,
  );
}
