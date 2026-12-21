import 'package:crabpay/core/app_routes/app_router.dart';
import 'package:crabpay/core/set_up/app_bootstrap.dart';
import 'package:crabpay/core/set_up/app_providers.dart';
import 'package:crabpay/core/set_up/web_url_strategy.dart';
import 'package:crabpay/views/app/view/material/material_crabpay_app.dart';
import 'package:crabpay/views/app/view/material/material_startup_error_app.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureWebUrlStrategy();

  final initialized = await AppBootstrap.init();
  if (initialized) {
    runApp(const AppProviders(child: CrabPayApp()));
    return;
  }

  runApp(MaterialStartupErrorApp(onRetry: _retryBootstrap));
}

Future<bool> _retryBootstrap() async {
  final initialized = await AppBootstrap.init();
  if (initialized) {
    runApp(const AppProviders(child: CrabPayApp()));
  }
  return initialized;
}

class CrabPayApp extends StatelessWidget {
  const CrabPayApp({super.key});

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      // TODO(platform-ui): Material Web UI
      return MaterialCrabPayApp(routerConfig: appRouter);
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // TODO(platform-ui): iOS (Cupertino) UI
      return MaterialCrabPayApp(routerConfig: appRouter);
    }
    // Material Android UI
    return MaterialCrabPayApp(routerConfig: appRouter);
  }
}
