import 'package:crabpay/core/backend/supabase/supabase_conf.dart';
import 'package:crabpay/core/local_storage/local_storage.dart';
import 'package:crabpay/core/set_up/get_it.dart';
import 'package:crabpay/core/utilities.dart' show getIt;
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppBootstrap {
  static bool _supabaseInitialized = false;
  static bool _localStorageInitialized = false;
  static bool _dependenciesSetUp = false;
  static Object? _lastError;

  static Object? get lastError => _lastError;

  /// Initializes app dependencies. Returns `false` when startup failed so the
  /// caller can render a retry screen instead of leaving a blank window.
  static Future<bool> init() async {
    WidgetsFlutterBinding.ensureInitialized();

    try {
      if (!_supabaseInitialized) {
        await Supabase.initialize(
          url: supabaseAccessConf['url']!,
          publishableKey: supabaseAccessConf['publishableKey']!,
        );
        _supabaseInitialized = true;
      }

      if (!_localStorageInitialized) {
        await AppLocalStorage.init();
        _localStorageInitialized = true;
      }

      if (!_dependenciesSetUp) {
        try {
          setupDependencies();
          _dependenciesSetUp = true;
        } catch (_) {
          await getIt.reset();
          rethrow;
        }
      }

      if (!kIsWeb) {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

        SystemChrome.setSystemUIOverlayStyle(
          const SystemUiOverlayStyle(
            statusBarColor: Color(0x00000000),
            systemNavigationBarColor: Color(0x00000000),
            systemNavigationBarDividerColor: Color(0x00000000),
          ),
        );
      }

      _lastError = null;
      return true;
    } catch (error, stackTrace) {
      _lastError = error;
      debugPrint('AppBootstrap failed: $error\n$stackTrace');
      return false;
    }
  }
}
