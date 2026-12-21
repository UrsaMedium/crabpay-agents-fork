import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';

enum AppState { active, paused }

class AppLifecycleService {
  final _stateControler = StreamController<AppState>.broadcast();
  late final AppLifecycleListener _listener;
  AppState? _lastWebState;

  Stream<AppState> get appStateStream => _stateControler.stream;

  AppLifecycleService() {
    _listener = AppLifecycleListener(
      onStateChange: (state) {
        if (!kIsWeb) {
          if (state == AppLifecycleState.resumed) {
            _stateControler.add(AppState.active);
          } else if (state == AppLifecycleState.paused) {
            _stateControler.add(AppState.paused);
          }
          return;
        }

        final AppState? nextState;
        if (state == AppLifecycleState.resumed) {
          nextState = AppState.active;
        } else if (state == AppLifecycleState.paused ||
            state == AppLifecycleState.inactive ||
            state == AppLifecycleState.hidden) {
          nextState = AppState.paused;
        } else {
          nextState = null;
        }

        if (nextState != null && nextState != _lastWebState) {
          _lastWebState = nextState;
          _stateControler.add(nextState);
        }
      },
    );
  }

  void dispose() {
    _listener.dispose();
    _stateControler.close();
  }
}
