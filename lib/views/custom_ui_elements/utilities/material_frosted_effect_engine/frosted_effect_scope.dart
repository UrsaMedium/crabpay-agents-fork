import 'package:crabpay/core/global_graphic_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/frosted_effect_config.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Exposes the active frosted effect configuration and graphics mode.
///
/// `FrostedContainer` reads it to decide whether to render a true frosted blur
/// or the cheap mimic fill. Any subtree can nest another scope to override the
/// defaults for a specific area.
class FrostedEffectScope extends InheritedWidget {
  final FrostedEffectConfig config;
  final bool highGraphics;

  const FrostedEffectScope({
    super.key,
    required this.config,
    required this.highGraphics,
    required super.child,
  });

  /// Returns the nearest scope, or `null` when none is present.
  static FrostedEffectScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<FrostedEffectScope>();
  }

  @override
  bool updateShouldNotify(FrostedEffectScope oldWidget) {
    return oldWidget.config != config || oldWidget.highGraphics != highGraphics;
  }
}

/// Bridges [GlobalGraphicBloc] into a [FrostedEffectScope].
///
/// Wire it once under the app's `MaterialApp` builder; every `FrostedContainer`
/// then follows the user's "High Graphics" switch automatically.
class FrostedEffectProvider extends StatelessWidget {
  final FrostedEffectConfig config;
  final Widget child;

  const FrostedEffectProvider({
    super.key,
    this.config = const FrostedEffectConfig(),
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final highGraphics = context.select<GlobalGraphicBloc, bool>((bloc) => bloc.state.highGraphics);
    return FrostedEffectScope(config: config, highGraphics: highGraphics, child: child);
  }
}
