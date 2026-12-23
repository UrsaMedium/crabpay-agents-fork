import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:crabpay/core/app_routes/auth_routes.dart';
import 'package:crabpay/core/app_routes/main_screen_routes.dart';
import 'package:crabpay/core/app_routes/other_routes.dart';
import 'package:crabpay/views/app/view/web_material/web_material_not_found_view.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home.path,
  redirect: (context, state) {
    if (!kIsWeb && state.error != null && state.uri.path != AppRoutes.home.path) {
      return AppRoutes.home.path;
    }
    return null;
  },
  onException: kIsWeb
      ? null
      : (context, state, router) {
          router.go(AppRoutes.home.path);
        },
  errorBuilder: kIsWeb
      ? (context, state) {
          final currentUri = state.uri.toString();
          return WebMaterialNotFoundView(
            onGoHome: () => context.go(AppRoutes.home.path),
            onReload: () => context.go(currentUri.isEmpty ? AppRoutes.home.path : currentUri),
          );
        }
      : null,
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
