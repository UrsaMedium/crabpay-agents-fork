import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MaterialRouteErrorView extends StatelessWidget {
  const MaterialRouteErrorView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = context.appColorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.explore_off_rounded, size: 56, color: scheme.error),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.pageNotFound,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => context.go(AppRoutes.home.path),
                      style: ElevatedButton.styleFrom(minimumSize: const Size(0, 48)),
                      icon: const Icon(Icons.home_rounded),
                      label: Text(context.l10n.goHome),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
