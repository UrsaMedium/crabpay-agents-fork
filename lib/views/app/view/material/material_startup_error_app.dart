import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/l10n/app_localizations.dart';
import 'package:crabpay/views/app/view/material/material_app_theme.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:material_ui/material_ui.dart';

class MaterialStartupErrorApp extends StatefulWidget {
  final Future<bool> Function() onRetry;
  const MaterialStartupErrorApp({super.key, required this.onRetry});

  @override
  State<MaterialStartupErrorApp> createState() => _MaterialStartupErrorAppState();
}

class _MaterialStartupErrorAppState extends State<MaterialStartupErrorApp> {
  bool _isRetrying = false;

  Future<void> _handleRetry() async {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);

    bool initialized = false;
    try {
      initialized = await widget.onRetry();
    } catch (_) {
      initialized = false;
    } finally {
      if (mounted && !initialized) {
        setState(() => _isRetrying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CrabPay',
      onGenerateTitle: (context) => context.l10n.crabPayTitle,
      theme: AppTheme.light(null),
      darkTheme: AppTheme.dark(null),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        // ignore: deprecated_member_use
        return MaterialUiCompatibilityBridge(child: child!);
      },
      home: Builder(
        builder: (context) {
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
                        Icon(Icons.cloud_off_rounded, size: 56, color: scheme.error),
                        const SizedBox(height: 16),
                        Text(
                          context.l10n.startupErrorTitle,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isRetrying ? null : _handleRetry,
                            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 48)),
                            icon: _isRetrying
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Icon(Icons.refresh_rounded),
                            label: Text(context.l10n.startupErrorRetry),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
