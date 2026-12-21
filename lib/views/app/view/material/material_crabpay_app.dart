import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/l10n/app_localizations.dart';
import 'package:crabpay/views/app/view/material/material_app_theme.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/material_global_loading_screen.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class MaterialCrabPayApp extends StatelessWidget {
  final RouterConfig<Object> routerConfig;
  const MaterialCrabPayApp({super.key, required this.routerConfig});

  @override
  Widget build(BuildContext context) {
    final isEn = context.watch<GlobalLanguageCubit>().state.isEn;
    return SafeArea(
      top: false,
      bottom: false,
      child: DynamicColorBuilder(
        builder: (lightDynamic, darkDynamic) {
          return MaterialApp.router(
            showPerformanceOverlay: false,
            debugShowCheckedModeBanner: false,
            title: 'CrabPay',
            onGenerateTitle: (context) => context.l10n.crabPayTitle,
            scaffoldMessengerKey: appScaffoldMessengerKey,
            scrollBehavior: const AppWebScrollBehavior(),
            theme: AppTheme.light(lightDynamic),
            darkTheme: AppTheme.dark(darkDynamic),
            routerConfig: routerConfig,
            locale: isEn ? const Locale('en') : const Locale('ru'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) {
              // ignore: deprecated_member_use
              return MaterialUiCompatibilityBridge(
                child: FrostedEffectProvider(
                  child: GlobalLoaderStack(child: child!),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
