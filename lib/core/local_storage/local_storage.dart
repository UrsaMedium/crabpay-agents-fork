import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_user.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class AppLocalStorage {
  static SharedPreferences? _preferences;
  static AppAuthUser? _tempUser;

  static SharedPreferences get _prefs => _preferences!;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('tempUserId')) {
      await prefs.setString('tempUserId', Uuid().v4());
    }
    final tempUserId = prefs.getString('tempUserId')!;
    final tempUser = AppAuthUser(
      id: tempUserId,
      email: 'tempUser_id=$tempUserId',
      isEmailVerified: false,
      isAnonymous: true,
      isAdmin: false,
      isLimbo: true,
    );
    if (!prefs.containsKey('cartItemIdsOnPayment')) {
      await prefs.setStringList('cartItemIdsOnPayment', []);
    }
    if (!prefs.containsKey('paymentLink')) {
      await prefs.setString('paymentLink', '');
    }

    _tempUser = tempUser;
    _preferences = prefs;
  }

  static AppAuthUser get tempUser {
    return _tempUser!;
  }

  static Future<void> saveCartItemsOnPayment(List<String> cartItemIds) async {
    await _prefs.setStringList('cartItemIdsOnPayment', cartItemIds);
  }

  static List<String>? getCartItemIdsOnPayment() {
    return _prefs.getStringList('cartItemIdsOnPayment');
  }

  static Future<void> savePaymentLink(String link) async {
    await _prefs.setString('paymentLink', link);
  }

  static String? getPaymentLink() {
    return _prefs.getString('paymentLink');
  }
}
