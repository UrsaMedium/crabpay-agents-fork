import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/driver/product_view_driver.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/orders_driver.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

bool _hasPriorRoute(BuildContext context) {
  return GoRouter.maybeOf(context)?.routerDelegate.currentConfiguration.isNotEmpty ?? false;
}

final List<RouteBase> otherRoutes = [
  GoRoute(
    path: AppRoutes.orders.path,
    name: AppRoutes.orders.name,
    redirect: (context, state) {
      if (!kIsWeb) return null;
      final hasSession = context.read<AuthBloc>().state.currentUser.hasActiveSession;
      if (!hasSession || !_hasPriorRoute(context)) {
        return AppRoutes.home.path;
      }
      return null;
    },
    builder: (context, state) => const OrdersViewDriver(),
  ),
  GoRoute(
    path: AppRoutes.productCard.path,
    name: AppRoutes.productCard.name,
    redirect: (context, state) {
      final productId = state.pathParameters['productId']?.trim() ?? '';
      if (productId.isEmpty) {
        return AppRoutes.home.path;
      }
      final products = context.read<DatabaseBloc>().state.products;
      if (products == null) {
        return kIsWeb ? null : AppRoutes.home.path;
      }
      final hasProduct = products.any((product) => product.id == productId);
      if (!hasProduct) {
        return AppRoutes.home.path;
      }
      return null;
    },
    pageBuilder: (context, state) {
      final productId = state.pathParameters['productId'] ?? '0';
      final tag = state.pathParameters['tag'] ?? '0';

      return CustomTransitionPage(
        key: state.pageKey,
        child: ProductViewDriver(productId: productId, tag: tag),
        transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(
          opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
          child: child,
        ),
      );
    },
  ),
];
