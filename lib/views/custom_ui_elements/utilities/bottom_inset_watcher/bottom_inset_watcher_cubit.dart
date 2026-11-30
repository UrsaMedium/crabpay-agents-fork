import 'dart:ui' show FlutterView, PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Reads the current logical bottom view inset (keyboard / IME height) from the
/// platform view.
typedef BottomInsetSnapshot = double;

/// Global source of the live bottom view inset (keyboard height) in logical
/// pixels.
///
/// Reads the raw [FlutterView.viewInsets] instead of `MediaQuery`, so it keeps
/// reporting the keyboard height even inside a `Scaffold` that already consumed
/// the bottom inset. Emits the raw height on every `didChangeMetrics`, giving
/// 1:1 (un-animated) updates while the keyboard slides in or out.
class BottomInsetWatcherCubit extends Cubit<double> with WidgetsBindingObserver {
  final BottomInsetSnapshot? Function() _reader;
  final bool _observeBinding;

  BottomInsetWatcherCubit({
    BottomInsetSnapshot? Function()? reader,
    bool observeBinding = true,
  }) : _reader = reader ?? _readPlatformInset,
       _observeBinding = observeBinding,
       super(_readInitial(reader ?? _readPlatformInset)) {
    if (_observeBinding) {
      WidgetsBinding.instance.addObserver(this);
    }
  }

  /// Re-reads the platform inset and emits it when it changed.
  void sync() {
    final double value = _readSafely(_reader);
    if (isClosed || value == state) return;
    emit(value);
  }

  @override
  void didChangeMetrics() => sync();

  @override
  Future<void> close() {
    if (_observeBinding) {
      WidgetsBinding.instance.removeObserver(this);
    }
    return super.close();
  }

  static double _readInitial(BottomInsetSnapshot? Function() reader) => _readSafely(reader);

  static double _readSafely(BottomInsetSnapshot? Function() reader) {
    try {
      return reader() ?? 0.0;
    } on FlutterError {
      // No binding initialized (pure Dart environment / tests): fall back to zero.
      return 0.0;
    }
  }

  static double _readPlatformInset() {
    final FlutterView? view = _currentView();
    if (view == null) return 0.0;

    final double devicePixelRatio = view.devicePixelRatio;
    if (devicePixelRatio <= 0) return 0.0;

    return view.viewInsets.bottom / devicePixelRatio;
  }

  static FlutterView? _currentView() {
    final PlatformDispatcher dispatcher = WidgetsBinding.instance.platformDispatcher;
    return dispatcher.implicitView ?? (dispatcher.views.isEmpty ? null : dispatcher.views.first);
  }
}
