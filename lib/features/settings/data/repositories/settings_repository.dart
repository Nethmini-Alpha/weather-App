import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  static const String _tempUnitKey = 'temp_unit';
  static const String _notificationsKey = 'notifications_enabled';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Temperature Unit (C or F)
  Future<String> getTempUnit() async {
    return _prefs.getString(_tempUnitKey) ?? 'C';
  }

  Future<bool> setTempUnit(String unit) async {
    return _prefs.setString(_tempUnitKey, unit);
  }

  // Notifications
  Future<bool> areNotificationsEnabled() async {
    return _prefs.getBool(_notificationsKey) ?? true;
  }

  Future<bool> setNotificationsEnabled(bool enabled) async {
    return _prefs.setBool(_notificationsKey, enabled);
  }

  // Convert temperature
  double convertTemperature(double celsius, String targetUnit) {
    if (targetUnit == 'F') {
      return (celsius * 9 / 5) + 32;
    }
    return celsius;
  }

  // Get temperature display string
  String formatTemperature(double temperature, String unit) {
    final converted = convertTemperature(temperature, unit);
    return '${converted.toStringAsFixed(1)}°$unit';
  }
}
