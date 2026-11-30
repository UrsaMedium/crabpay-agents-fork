import 'package:crabpay/core/app_services/app_lifecycle.dart';
import 'package:crabpay/core/backend/admin/admin_chat_service/admin_chat_inner_circle/admin_inner_chat_handler.dart';
import 'package:crabpay/core/backend/admin/admin_chat_service/admin_chat_outer_circle/admin_outer_chat_handler.dart';
import 'package:crabpay/core/backend/admin/admin_database/admin_db_inner_circle/admin_inner_database_handler.dart';
import 'package:crabpay/core/backend/admin/admin_database/admin_outer_database_handler/admin_outer_database_handler_with_supabase.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_inner_interface.dart';
import 'package:crabpay/core/backend/authentication/auth_outer_circle/supabase_outer_auth_interface.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/inner_chat_handler.dart';
import 'package:crabpay/core/backend/chat_service/chat_outer_circle/outer_chat_handler.dart';
import 'package:crabpay/core/backend/connection_monitoring/inner_monitor/inner_connection_monitor.dart';
import 'package:crabpay/core/backend/connection_monitoring/outer_monitor/connection_monitor_to_supabase_at_regred.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/inner_database_handler.dart';
import 'package:crabpay/core/backend/database/general_db/db_outer_circle/outer_database_handler_with_supabase.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/inner_cart_handler.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_outer_circle/outer_cart_handler_with_supabase.dart';
import 'package:crabpay/core/backend/pyament_services/payment_service.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/bottom_inset_watcher/bottom_inset_watcher_cubit.dart';

import '../utilities.dart';

void setupDependencies() {
  getIt.registerSingleton<AuthInnerInterface>(SupabaseOuterAuthInterface());
  getIt.registerSingleton<AppLifecycleService>(AppLifecycleService());
  getIt.registerSingleton<InnerConnectionMonitor>(
    ConnectionMonitorToSupabaseAtRegred(
      appLifecycleService: getIt<AppLifecycleService>(),
    ),
  );
  //
  getIt.registerLazySingleton<InnerChatHandler>(
    () => OuterChatHandlerWithSupabase(
      appLifecycleService: getIt<AppLifecycleService>(),
      connectionMonitor: getIt<InnerConnectionMonitor>(),
    ),
  );
  getIt.registerLazySingleton<AdminInnerChatHandler>(
    () => AdminOuterChatHandlerWithSupabase(),
  );
  //
  getIt.registerLazySingleton<InnerDatabaseHandler>(
    () => OuterDatabaseHandlerWithSupabase(),
  );
  getIt.registerLazySingleton<AdminInnerDatabaseHandler>(
    () => AdminOuterDatabaseHandlerWithSupabase(),
  );
  //
  getIt.registerLazySingleton<InnerCartHandler>(
    () => OuterCartHandlerWithSupabase(
      appLifecycleService: getIt<AppLifecycleService>(),
      connectionMonitor: getIt<InnerConnectionMonitor>(),
    ),
  );
  //
  getIt.registerLazySingleton<PaymentOuterHandler>(() => PaymentOuterHandler());
  getIt.registerSingleton<BottomInsetWatcherCubit>(BottomInsetWatcherCubit());
}
