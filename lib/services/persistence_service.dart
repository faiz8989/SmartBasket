import 'package:shared_preferences/shared_preferences.dart';

class PersistenceService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    if (_prefs == null) throw Exception('PersistenceService not initialized');
    return _prefs!;
  }

  // Onboarding
  static bool get hasSeenOnboarding => prefs.getBool('has_seen_onboarding') ?? false;
  static Future<void> setSeenOnboarding() => prefs.setBool('has_seen_onboarding', true);

  // Theme
  static bool get isDarkMode => prefs.getBool('is_dark_mode') ?? false;
  static Future<void> setDarkMode(bool value) => prefs.setBool('is_dark_mode', value);

  // Shopping mode
  static String get shoppingMode => prefs.getString('shopping_mode') ?? 'budget';
  static Future<void> setShoppingMode(String mode) => prefs.setString('shopping_mode', mode);

  // Dietary filters
  static List<String> get dietaryFilters => prefs.getStringList('dietary_filters') ?? [];
  static Future<void> setDietaryFilters(List<String> filters) =>
      prefs.setStringList('dietary_filters', filters);

  // Enabled stores
  static List<String> get enabledStores =>
      prefs.getStringList('enabled_stores') ?? ['tesco', 'asda', 'sainsburys', 'aldi', 'lidl', 'morrisons'];
  static Future<void> setEnabledStores(List<String> stores) =>
      prefs.setStringList('enabled_stores', stores);

  // Basket persistence (JSON)
  static String? get savedBasketJson => prefs.getString('saved_basket');
  static Future<void> saveBasketJson(String json) => prefs.setString('saved_basket', json);
  static Future<void> clearBasketJson() => prefs.remove('saved_basket');

  // Shopping lists persistence (JSON)
  static String? get savedListsJson => prefs.getString('saved_lists');
  static Future<void> saveListsJson(String json) => prefs.setString('saved_lists', json);

  // Price alerts
  static List<String> get priceAlertProductIds =>
      prefs.getStringList('price_alert_product_ids') ?? [];
  static Future<void> setPriceAlertProductIds(List<String> ids) =>
      prefs.setStringList('price_alert_product_ids', ids);

  // Notifications enabled
  static bool get notificationsEnabled => prefs.getBool('notifications_enabled') ?? true;
  static Future<void> setNotificationsEnabled(bool value) =>
      prefs.setBool('notifications_enabled', value);
}
