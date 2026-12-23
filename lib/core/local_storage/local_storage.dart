import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_user.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class AppLocalStorage {
  static SharedPreferences? _preferences;
  static bool _initialized = false;
  static AppAuthUser? _tempUser;

  static bool _memoryCartFallback = false;
  static List<String> _memoryCartItemIdsOnPayment = <String>[];
  static bool _memoryPaymentLinkFallback = false;
  static String _memoryPaymentLink = '';
  static bool _memoryIsEnLangFallback = false;
  static bool _memoryIsEnLang = false;

  static AppAuthUser _buildTempUser(String id) {
    return AppAuthUser(
      id: id,
      email: 'tempUser_id=$id',
      isEmailVerified: false,
      isAnonymous: true,
      isAdmin: false,
      isLimbo: true,
    );
  }

  static Future<void> init() async {
    try {
      _preferences = await SharedPreferences.getInstance();
    } catch (_) {
      _preferences = null;
    }

    String? tempUserId;
    try {
      tempUserId = _preferences?.getString('tempUserId');
      if (tempUserId == null || tempUserId.isEmpty) {
        tempUserId = const Uuid().v4();
        await _preferences?.setString('tempUserId', tempUserId);
      }
    } catch (_) {
      tempUserId = const Uuid().v4();
    }

    _tempUser = _buildTempUser(tempUserId);

    try {
      if (_preferences != null) {
        if (!_preferences!.containsKey('cartItemIdsOnPayment')) {
          await _preferences!.setStringList('cartItemIdsOnPayment', <String>[]);
        }
        _memoryCartItemIdsOnPayment = List<String>.from(
          _preferences!.getStringList('cartItemIdsOnPayment') ?? <String>[],
        );

        if (!_preferences!.containsKey('paymentLink')) {
          await _preferences!.setString('paymentLink', '');
        }
        _memoryPaymentLink = _preferences!.getString('paymentLink') ?? '';
        _memoryIsEnLang = _preferences!.getBool('isEnLang') ?? false;
      }
    } catch (_) {
      _memoryCartFallback = true;
      _memoryPaymentLinkFallback = true;
      _memoryIsEnLangFallback = true;
    }

    _initialized = true;
  }

  static AppAuthUser get tempUser {
    return _tempUser ??= _buildTempUser(const Uuid().v4());
  }

  static Future<void> saveCartItemsOnPayment(List<String> cartItemIds) async {
    _memoryCartItemIdsOnPayment = List<String>.from(cartItemIds);
    if (_memoryCartFallback) return;
    try {
      await _preferences?.setStringList('cartItemIdsOnPayment', cartItemIds);
    } catch (_) {
      _memoryCartFallback = true;
    }
  }

  static List<String>? getCartItemIdsOnPayment() {
    if (!_memoryCartFallback) {
      try {
        final stored = _preferences?.getStringList('cartItemIdsOnPayment');
        if (stored != null) return stored;
      } catch (_) {
        _memoryCartFallback = true;
      }
    }
    return List<String>.from(_memoryCartItemIdsOnPayment);
  }

  static Future<void> savePaymentLink(String link) async {
    _memoryPaymentLink = link;
    if (_memoryPaymentLinkFallback) return;
    try {
      await _preferences?.setString('paymentLink', link);
    } catch (_) {
      _memoryPaymentLinkFallback = true;
    }
  }

  static String? getPaymentLink() {
    if (!_memoryPaymentLinkFallback) {
      try {
        final stored = _preferences?.getString('paymentLink');
        if (stored != null) return stored;
      } catch (_) {
        _memoryPaymentLinkFallback = true;
      }
    }
    return _memoryPaymentLink;
  }

  static Future<void> saveIsEnLang(bool isEn) async {
    if (!_initialized) return;
    _memoryIsEnLang = isEn;
    if (_memoryIsEnLangFallback) return;
    try {
      await _preferences?.setBool('isEnLang', isEn);
    } catch (_) {
      _memoryIsEnLangFallback = true;
    }
  }

  static bool getIsEnLang() {
    if (!_initialized) return false;
    if (!_memoryIsEnLangFallback) {
      try {
        final stored = _preferences?.getBool('isEnLang');
        if (stored != null) return stored;
      } catch (_) {
        _memoryIsEnLangFallback = true;
      }
    }
    return _memoryIsEnLang;
  }
}
