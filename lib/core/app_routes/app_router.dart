import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:crabpay/core/app_routes/auth_routes.dart';
import 'package:crabpay/core/app_routes/main_screen_routes.dart';
import 'package:crabpay/core/app_routes/other_routes.dart';
import 'package:crabpay/views/app/view/material/material_route_error_view.dart';
import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home.path,
  errorBuilder: (context, state) => const MaterialRouteErrorView(),
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.root.path,
      name: AppRoutes.root.name,
      redirect: (context, state) => AppRoutes.home.path,
    ),
    ...mainScreenShellRoutes,
    ...otherRoutes,
    ...authRoutes,
  ],
);
