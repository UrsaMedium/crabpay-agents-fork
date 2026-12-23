import 'package:crabpay/views/main_screen/_sub/orders_view/driver/crab_order_model.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/material/order_card/material_order_details.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/material/search/custom_syncfusion_date_range_dialog.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/web_material/order_card/web_material_order_details.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/web_material/search/web_material_date_range_dialog.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

Future<PickerDateRange?> showOrdersDateRangePickerDialog({
  required BuildContext context,
  required OrdersViewLayout layout,
}) {
  if (kIsWeb) {
    return showWebMaterialOrdersDateRangePickerDialog(context: context, layout: layout);
  }
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    // TODO(platform-ui): iOS (Cupertino) UI
    return openDateRangePicker(context, layout: layout);
  }
  // Material Android UI
  return openDateRangePicker(context, layout: layout);
}

Future<void> showOrdersOrderDetailsDialog({
  required BuildContext context,
  required CrabOrder order,
  required OrdersViewLayout layout,
  required Function(String) onSupportSendMessagePressed,
}) {
  if (kIsWeb) {
    return showWebMaterialOrdersOrderDetailsDialog(
      context: context,
      order: order,
      layout: layout,
      onSupportSendMessagePressed: onSupportSendMessagePressed,
    );
  }
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    // TODO(platform-ui): iOS (Cupertino) UI
    return showMaterialOrderDetailsDialog(
      context: context,
      order: order,
      layout: layout,
      onSupportSendMessagePressed: onSupportSendMessagePressed,
    );
  }
  // Material Android UI
  return showMaterialOrderDetailsDialog(
    context: context,
    order: order,
    layout: layout,
    onSupportSendMessagePressed: onSupportSendMessagePressed,
  );
}
