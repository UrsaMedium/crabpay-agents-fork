import 'dart:async';
import 'dart:developer' as developer;
import 'dart:math' as math;

import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/global_loading_screen/material_global_loading_screen.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/global_loading_screen/web_material_global_loading_screen.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Layout values for the full-screen loading overlay.
@immutable
class GlobalLoadingScreenLayout extends Equatable {
  /// Width and height of the spinner.
  final double indicatorSize;

  /// Stroke width of the spinner.
  final double indicatorStrokeWidth;

  const GlobalLoadingScreenLayout({
    required this.indicatorSize,
    required this.indicatorStrokeWidth,
  });

  factory GlobalLoadingScreenLayout.fromAppLayout(AppLayoutState layout) {
    return GlobalLoadingScreenLayout(
      indicatorSize: math.max(36.0, layout.width * 0.1),
      indicatorStrokeWidth: math.max(3.0, layout.standardPadding / 2),
    );
  }

  @override
  List<Object?> get props => [indicatorSize, indicatorStrokeWidth];
}

@immutable
class GlobalLoadingScreenState extends Equatable {
  final GlobalLoadingScreenLayout layout;

  const GlobalLoadingScreenState({required this.layout});

  factory GlobalLoadingScreenState.fromLayout(AppLayoutState layout) =>
      GlobalLoadingScreenState(layout: GlobalLoadingScreenLayout.fromAppLayout(layout));

  GlobalLoadingScreenState copyWith({GlobalLoadingScreenLayout? layout}) =>
      GlobalLoadingScreenState(layout: layout ?? this.layout);

  @override
  List<Object?> get props => [layout];
}

class GlobalLoadingScreenCubit extends Cubit<GlobalLoadingScreenState> {
  final AppLayoutCubit _appLayoutCubit;
  late final StreamSubscription _layoutSubscription;

  GlobalLoadingScreenCubit({required AppLayoutCubit layoutCubit})
    : _appLayoutCubit = layoutCubit,
      super(GlobalLoadingScreenState.fromLayout(layoutCubit.state)) {
    _layoutSubscription = _appLayoutCubit.stream.listen(
      (layoutState) => _syncLayout(layoutState),
    );
  }

  void _syncLayout(AppLayoutState layout) => emit(
    state.copyWith(layout: GlobalLoadingScreenLayout.fromAppLayout(layout)),
  );

  @override
  Future<void> close() {
    _layoutSubscription.cancel();
    return super.close();
  }
}

class GlobalLoadingScreen {
  static final GlobalLoadingScreen _instance = GlobalLoadingScreen._internal();
  factory GlobalLoadingScreen() => _instance;
  GlobalLoadingScreen._internal();

  final ValueNotifier<bool> _isLoading = ValueNotifier<bool>(false);

  void show() {
    developer.log('loading is called');
    if (_isLoading.value) return;

    _isLoading.value = true;
  }

  void hide() {
    developer.log('hiding is called');
    if (!_isLoading.value) return;

    _isLoading.value = false;
  }
}

class GlobalLoaderStack extends StatefulWidget {
  final Widget child;

  const GlobalLoaderStack({super.key, required this.child});

  @override
  State<GlobalLoaderStack> createState() => _GlobalLoaderStackState();
}

class _GlobalLoaderStackState extends State<GlobalLoaderStack> {
  late final GlobalLoadingScreenCubit _globalLoadingScreenCubit;

  @override
  void initState() {
    _globalLoadingScreenCubit = GlobalLoadingScreenCubit(
      layoutCubit: context.read<AppLayoutCubit>(),
    );
    super.initState();
  }

  @override
  void dispose() {
    _globalLoadingScreenCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _globalLoadingScreenCubit,
      child: Builder(
        builder: (context) {
          final layout = context.select<GlobalLoadingScreenCubit, GlobalLoadingScreenLayout>(
            (cubit) => cubit.state.layout,
          );
          return Stack(
            children: [
              widget.child,
              ValueListenableBuilder(
                valueListenable: GlobalLoadingScreen()._isLoading,
                builder: (context, loading, _) {
                  if (!loading) return const SizedBox.shrink();
                  if (kIsWeb) {
                    return WebMaterialGlobalLoadingOverlay(layout: layout);
                  }
                  final materialAndroidView = MaterialGlobalLoadingOverlay(layout: layout);
                  if (defaultTargetPlatform == TargetPlatform.iOS) {
                    // TODO(platform-ui): iOS (Cupertino) UI
                    return materialAndroidView;
                  }
                  return materialAndroidView;
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
