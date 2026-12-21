import 'dart:async';

import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_states.dart';
import 'package:crabpay/core/backend/connection_monitoring/inner_monitor/connection_monitor_cubit.dart';
import 'package:crabpay/core/backend/connection_monitoring/inner_monitor/inner_connection_monitor.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/cart_bloc/cart_bloc.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/cart_bloc/cart_bloc_state.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/main_screen/driver/main_screen_cubit.dart';
import 'package:flutter/widgets.dart' show GlobalKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthBloc extends Mock implements AuthBloc {}

class _MockCartBloc extends Mock implements CartBloc {}

class _FakeConnectionMonitor implements InnerConnectionMonitor {
  final StreamController<ServerConnectionStatus> _controller = StreamController<ServerConnectionStatus>.broadcast();
  ServerConnectionStatus _status;

  _FakeConnectionMonitor({ServerConnectionStatus initialStatus = ServerConnectionStatus.online}) : _status = initialStatus;

  void emitStatus(ServerConnectionStatus status) {
    _status = status;
    _controller.add(status);
  }

  @override
  ServerConnectionStatus get currentStatus => _status;

  @override
  Stream<ServerConnectionStatus> get statusStream => _controller.stream;

  @override
  void dispose() {
    _controller.close();
  }
}

void main() {
  group('GlobalLanguageCubit', () {
    test('defaults safely when AppLocalStorage is uninitialized and toggles isEn', () {
      final cubit = GlobalLanguageCubit();
      addTearDown(cubit.close);

      expect(cubit.state.isEn, isFalse);

      cubit.setEnLang(isEn: true);
      expect(cubit.state.isEn, isTrue);

      cubit.setEnLang(isEn: false);
      expect(cubit.state.isEn, isFalse);
    });
  });

  group('MainScreenCubit connection sync', () {
    test('seeds and updates isOnline from ConnectionMonitorCubit', () async {
      final authBloc = _MockAuthBloc();
      final cartBloc = _MockCartBloc();
      final authController = StreamController<AuthState>.broadcast();
      final cartController = StreamController<CartState>.broadcast();
      addTearDown(authController.close);
      addTearDown(cartController.close);

      when(() => authBloc.state).thenReturn(const AuthStateLoading());
      when(() => authBloc.stream).thenAnswer((_) => authController.stream);
      when(() => cartBloc.state).thenReturn(const CartState());
      when(() => cartBloc.stream).thenAnswer((_) => cartController.stream);

      final monitor = _FakeConnectionMonitor(initialStatus: ServerConnectionStatus.offline);
      addTearDown(monitor.dispose);
      final connectionCubit = ConnectionMonitorCubit(connectionMonitor: monitor);
      addTearDown(connectionCubit.close);
      final layoutCubit = AppLayoutCubit(observeBinding: false);
      addTearDown(layoutCubit.close);

      final mainCubit = MainScreenCubit(
        authBloc: authBloc,
        cartBloc: cartBloc,
        globalKey: GlobalKey(),
        layoutCubit: layoutCubit,
        connectionMonitorCubit: connectionCubit,
      );
      addTearDown(mainCubit.close);

      expect(mainCubit.state.isOnline, isFalse);

      monitor.emitStatus(ServerConnectionStatus.online);
      await Future<void>.delayed(Duration.zero);
      expect(mainCubit.state.isOnline, isTrue);

      monitor.emitStatus(ServerConnectionStatus.offline);
      await Future<void>.delayed(Duration.zero);
      expect(mainCubit.state.isOnline, isFalse);
    });
  });
}
