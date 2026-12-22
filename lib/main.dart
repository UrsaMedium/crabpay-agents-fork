import 'package:crabpay/core/app_routes/app_router.dart';
import 'package:crabpay/core/set_up/app_bootstrap.dart';
import 'package:crabpay/core/set_up/app_providers.dart';
import 'package:crabpay/views/app/view/material/material_crabpay_app.dart';
import 'package:crabpay/views/app/view/web_material/web_material_crabpay_app.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';

Future<void> main() async {
  await AppBootstrap.init();
  runApp(const AppProviders(child: CrabPayApp()));
}

class CrabPayApp extends StatelessWidget {
  const CrabPayApp({super.key});

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return WebMaterialCrabPayApp(routerConfig: appRouter);
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // TODO(platform-ui): iOS (Cupertino) UI
      return MaterialCrabPayApp(routerConfig: appRouter);
    }
    // Material Android UI
    return MaterialCrabPayApp(routerConfig: appRouter);
  }
}
