import 'package:crabpay/core/app_routes/app_routes.dart';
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
import 'package:go_router/go_router.dart';

final List<RouteBase> mainScreenShellRoutes = [
  GoRoute(
    path: AppRoutes.profileSheet.path,
    name: AppRoutes.profileSheet.name,
    redirect: (context, state) =>
        (GoRouter.maybeOf(context)?.routerDelegate.currentConfiguration.isEmpty ?? true) ? AppRoutes.home.path : null,
    pageBuilder: (context, state) => buildAppSheetPage(key: state.pageKey, child: const ProfileSheetDriver()),
  ),
  GoRoute(
    path: AppRoutes.settingsSheet.path,
    name: AppRoutes.settingsSheet.name,
    redirect: (context, state) =>
        (GoRouter.maybeOf(context)?.routerDelegate.currentConfiguration.isEmpty ?? true) ? AppRoutes.home.path : null,
    pageBuilder: (context, state) => buildAppSheetPage(key: state.pageKey, child: const SettingsSheetDriver()),
  ),
  GoRoute(
    path: AppRoutes.itemsOnPaymentSheet.path,
    name: AppRoutes.itemsOnPaymentSheet.name,
    redirect: (context, state) =>
        (GoRouter.maybeOf(context)?.routerDelegate.currentConfiguration.isEmpty ?? true) ? AppRoutes.cart.path : null,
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
                builder: (context, state) {
                  final threadId = state.pathParameters['threadId'] ?? '';
                  final threadTitle = state.extra is String ? state.extra as String : null;
                  return SupportPageDriver(threadId: threadId, threadTitle: threadTitle);
                },
              ),
            ],
          ),
        ],
      ),
    ],
  ),
];
