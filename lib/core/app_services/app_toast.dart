import 'dart:developer' as developer;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:material_ui/material_ui.dart';

enum AppToastDuration { short, long }

class AppToast {
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  static Future<void> show({required String msg, AppToastDuration duration = AppToastDuration.short}) async {
    final toastLength = duration == AppToastDuration.long ? Toast.LENGTH_LONG : Toast.LENGTH_SHORT;

    if (!kIsWeb) {
      await Fluttertoast.showToast(msg: msg, toastLength: toastLength);
      return;
    }

    final durationSeconds = duration == AppToastDuration.long ? 4 : 2;
    try {
      final shown = await Fluttertoast.showToast(
        msg: msg,
        toastLength: toastLength,
        timeInSecForIosWeb: durationSeconds,
        gravity: ToastGravity.BOTTOM,
      );
      if (shown != true) {
        _showWebFallback(msg, durationSeconds: durationSeconds, reason: 'Fluttertoast returned $shown');
      }
    } catch (e, stackTrace) {
      _showWebFallback(
        msg,
        durationSeconds: durationSeconds,
        reason: 'Fluttertoast threw: $e',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  static void _showWebFallback(
    String msg, {
    required int durationSeconds,
    required String reason,
    Object? error,
    StackTrace? stackTrace,
  }) {
    developer.log(reason, name: 'AppToast', error: error, stackTrace: stackTrace);
    final messenger = scaffoldMessengerKey.currentState;
    if (messenger == null) {
      developer.log('AppToast fallback: $msg', name: 'AppToast');
      return;
    }
    try {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(msg),
            duration: Duration(seconds: durationSeconds),
          ),
        );
    } catch (e, stackTrace) {
      developer.log('AppToast SnackBar fallback failed: $e', name: 'AppToast', error: e, stackTrace: stackTrace);
    }
  }
}
