import 'dart:developer' as developer;

import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/drivers/global_loading_screen_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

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
                  return _MaterialGlobalLoadingOverlay(layout: layout);
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MaterialGlobalLoadingOverlay extends StatelessWidget {
  final GlobalLoadingScreenLayout layout;

  const _MaterialGlobalLoadingOverlay({required this.layout});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ModalBarrier(
          dismissible: false,
          color: context.appColorScheme.primary,
        ),
        Center(
          child: SizedBox(
            width: layout.indicatorSize,
            height: layout.indicatorSize,
            child: CircularProgressIndicator(
              strokeWidth: layout.indicatorStrokeWidth,
              valueColor: AlwaysStoppedAnimation<Color>(
                context.appColorScheme.onPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
