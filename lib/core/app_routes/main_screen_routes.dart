import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/views/main_screen/_sub/settings_sheet/driver/settings_sheet_driver.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/driver/store_category_driver.dart';
import 'package:crabpay/views/main_screen/driver/main_screen_driver.dart';
import 'package:crabpay/views/main_screen/_sub/profile_sheet/driver/profile_sheet_driver.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/cart_page/driver/cart_page_driver.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_driver.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/home_page/driver/home_page_driver.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/store_page/driver/store_page_driver.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/driver/support_threads_driver.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/thread_view/driver/support_page_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_sheet_page.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

bool _hasPriorRoute(BuildContext context) {
  return GoRouter.maybeOf(context)?.routerDelegate.currentConfiguration.isNotEmpty ?? false;
}

final List<RouteBase> mainScreenShellRoutes = [
  GoRoute(
    path: AppRoutes.profileSheet.path,
    name: AppRoutes.profileSheet.name,
    redirect: (context, state) {
      if (kIsWeb && !_hasPriorRoute(context)) {
        return AppRoutes.home.path;
      }
      return null;
    },
    pageBuilder: (context, state) => buildAppSheetPage(key: state.pageKey, child: const ProfileSheetDriver()),
  ),
  GoRoute(
    path: AppRoutes.settingsSheet.path,
    name: AppRoutes.settingsSheet.name,
    redirect: (context, state) {
      if (kIsWeb && !_hasPriorRoute(context)) {
        return AppRoutes.home.path;
      }
      return null;
    },
    pageBuilder: (context, state) => buildAppSheetPage(key: state.pageKey, child: const SettingsSheetDriver()),
  ),
  GoRoute(
    path: AppRoutes.itemsOnPaymentSheet.path,
    name: AppRoutes.itemsOnPaymentSheet.name,
    redirect: (context, state) {
      if (kIsWeb && !_hasPriorRoute(context)) {
        return AppRoutes.cart.path;
      }
      return null;
    },
    pageBuilder: (context, state) => buildAppSheetPage(
      key: state.pageKey,
      child: const OrdersOnPaymentSheetDriver(),
    ),
  ),
  StatefulShellRoute(
    builder: (context, state, navigationShell) {
      return navigationShell;
    },
    navigatorContainerBuilder: (context, navigationShell, children) {
      return MainScreenDriver(
        navigationShell: navigationShell,
        children: children,
      );
    },
    branches: <StatefulShellBranch>[
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.home.path,
            name: AppRoutes.home.name,
            builder: (context, state) => const HomePageDriver(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.store.path,
            name: AppRoutes.store.name,
            builder: (context, state) => const StorePageDriver(),
            routes: [
              GoRoute(
                path: AppRoutes.storeCategoryView.path,
                name: AppRoutes.storeCategoryView.name,
                redirect: (context, state) {
                  final tag = state.pathParameters['tag']?.trim() ?? '';
                  if (tag.isEmpty) {
                    return AppRoutes.store.path;
                  }
                  final products = context.read<DatabaseBloc>().state.products;
                  if (kIsWeb && products != null && !products.any((product) => product.category == tag)) {
                    return AppRoutes.store.path;
                  }
                  return null;
                },
                builder: (context, state) {
                  return StoreCategoryViewDriver(
                    tag: state.pathParameters['tag'] ?? '',
                  );
                },
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.cart.path,
            name: AppRoutes.cart.name,
            builder: (context, state) => const CartPageDriver(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.support.path,
            name: AppRoutes.support.name,
            builder: (context, state) => const SupportThreadsDriver(),
            routes: [
              GoRoute(
                path: AppRoutes.supportThread.path,
                name: AppRoutes.supportThread.name,
                redirect: (context, state) {
                  if (!kIsWeb) return null;
                  final hasSession = context.read<AuthBloc>().state.currentUser.hasActiveSession;
                  if (!hasSession || !_hasPriorRoute(context)) {
                    return AppRoutes.support.path;
                  }
                  return null;
                },
                builder: (context, state) => SupportPageDriver(
                  threadTitle: state.extra as String?,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  ),
];
