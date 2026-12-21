import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:crabpay/core/app_routes/auth_routes.dart';
import 'package:crabpay/core/app_routes/main_screen_routes.dart';
import 'package:crabpay/core/app_routes/other_routes.dart';
import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home.path,
  redirect: (context, state) {
    if (state.error != null && state.uri.path != AppRoutes.home.path) {
      return AppRoutes.home.path;
    }
    return null;
  },
  onException: (context, state, router) {
    router.go(AppRoutes.home.path);
  },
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
