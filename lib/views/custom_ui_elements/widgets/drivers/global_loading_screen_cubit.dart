import 'dart:async';
import 'dart:math' as math;

import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:equatable/equatable.dart';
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
