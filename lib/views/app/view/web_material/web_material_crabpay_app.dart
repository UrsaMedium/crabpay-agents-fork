import 'dart:ui' show PointerDeviceKind;

import 'package:crabpay/core/app_services/app_toast.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/l10n/app_localizations.dart';
import 'package:crabpay/views/app/view/web_material/web_material_app_theme.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/global_loading_screen/global_loading_screen_driver.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialCrabPayApp extends StatefulWidget {
  final RouterConfig<Object> routerConfig;

  const WebMaterialCrabPayApp({super.key, required this.routerConfig});

  @override
  State<WebMaterialCrabPayApp> createState() => _WebMaterialCrabPayAppState();
}

class _WebMaterialCrabPayAppState extends State<WebMaterialCrabPayApp> {
  final _overlayKey = GlobalKey<OverlayState>();
  late final List<OverlayEntry> _initialEntries = [
    OverlayEntry(builder: (context) => _RouterChildScope.of(context)),
  ];

  @override
  Widget build(BuildContext context) {
    final isEn = context.select<GlobalLanguageCubit, bool>((cubit) => cubit.state.isEn);
    return SafeArea(
      top: false,
      bottom: false,
      child: MaterialApp.router(
        showPerformanceOverlay: false,
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) => context.l10n.crabPayDemo,
        scaffoldMessengerKey: AppToast.scaffoldMessengerKey,
        theme: WebMaterialAppTheme.light(),
        darkTheme: WebMaterialAppTheme.dark(),
        routerConfig: widget.routerConfig,
        locale: isEn ? const Locale('en') : const Locale('ru'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        scrollBehavior: const _WebMaterialScrollBehavior(),
        builder: (context, child) {
          // ignore: deprecated_member_use
          return MaterialUiCompatibilityBridge(
            child: FrostedEffectProvider(
              child: GlobalLoaderStack(
                child: _RouterChildScope(
                  childWidget: child ?? const SizedBox.shrink(),
                  child: Overlay(
                    key: _overlayKey,
                    initialEntries: _initialEntries,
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

class _RouterChildScope extends InheritedWidget {
  final Widget childWidget;

  const _RouterChildScope({
    required this.childWidget,
    required super.child,
  });

  static Widget of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_RouterChildScope>();
    assert(scope != null, '_RouterChildScope must be an ancestor of the root OverlayEntry.');
    return scope!.childWidget;
  }

  @override
  bool updateShouldNotify(_RouterChildScope oldWidget) => childWidget != oldWidget.childWidget;
}

class _WebMaterialScrollBehavior extends MaterialScrollBehavior {
  const _WebMaterialScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}
