import 'dart:developer' as developer;

import 'package:crabpay/core/local_storage/local_storage.dart';
import 'package:crabpay/l10n/app_localizations.dart';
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
    _showWebSnackBar(msg, durationSeconds: durationSeconds);
  }

  static Future<void> showErrorKey(String key, {AppToastDuration duration = AppToastDuration.short}) async {
    final resolved = _resolveErrorKey(key, _resolveLocalizations());
    return show(msg: resolved, duration: duration);
  }

  static AppLocalizations _resolveLocalizations() {
    final context = scaffoldMessengerKey.currentContext;
    if (context != null) {
      try {
        final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
        if (l10n != null) return l10n;
      } catch (_) {
        // Fall back to the persisted language preference below.
      }
    }
    return lookupAppLocalizations(AppLocalStorage.getIsEnLang() ? const Locale('en') : const Locale('ru'));
  }

  static String _resolveErrorKey(String key, AppLocalizations l10n) {
    return switch (key) {
      'failedToFetchCartItems' => l10n.failedToFetchCartItems,
      'failedToLoadOrderHistory' => l10n.failedToLoadOrderHistory,
      'failedToFilterOrderHistory' => l10n.failedToFilterOrderHistory,
      'failedToDeleteTheCart' => l10n.failedToDeleteTheCart,
      'failedToAddTheCart' => l10n.failedToAddTheCart,
      'failedToFetchPendingOrders' => l10n.failedToFetchPendingOrders,
      'failedToFetchProducts' => l10n.failedToFetchProducts,
      'failedToFetchFields' => l10n.failedToFetchFields,
      'failedToFetchCurrencies' => l10n.failedToFetchCurrencies,
      'failedToFetchFeaturedProducts' => l10n.failedToFetchFeaturedProducts,
      'failedToAddUserPreference' => l10n.failedToAddUserPreference,
      'failedToFetchUserPreference' => l10n.failedToFetchUserPreference,
      'failedToDeleteUserPreference' => l10n.failedToDeleteUserPreference,
      'failedToGetOrCreate' => l10n.failedToGetOrCreate,
      'failedToSendMessagePlease' => l10n.failedToSendMessagePlease,
      _ => key,
    };
  }

  static void _showWebSnackBar(String msg, {required int durationSeconds}) {
    final messenger = scaffoldMessengerKey.currentState;
    if (messenger == null) {
      developer.log('AppToast skipped (no ScaffoldMessenger): $msg', name: 'AppToast');
      return;
    }
    final context = scaffoldMessengerKey.currentContext;
    final mediaQueryWidth = context == null ? null : MediaQuery.maybeOf(context)?.size.width;
    final view = context == null ? null : View.maybeOf(context);
    final width = mediaQueryWidth ?? (view == null ? null : view.physicalSize.width / view.devicePixelRatio);
    final useFixedWidth = width != null && width > 600.0;
    try {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(msg),
            duration: Duration(seconds: durationSeconds),
            behavior: SnackBarBehavior.floating,
            width: useFixedWidth ? 568.0 : null,
            margin: useFixedWidth ? null : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        );
    } catch (e, stackTrace) {
      developer.log('AppToast SnackBar failed: $e', name: 'AppToast', error: e, stackTrace: stackTrace);
    }
  }
}
