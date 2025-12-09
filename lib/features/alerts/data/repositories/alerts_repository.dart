import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../models/weather_alert_model.dart';

class AlertsRepository {
  static const String _alertsKey = 'weather_alerts';
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Create - Add an alert
  Future<bool> addAlert(WeatherAlertModel alert) async {
    try {
      final alerts = await getAllAlerts();
      alerts.add(alert);
      final jsonList = alerts.map((a) => jsonEncode(a.toJson())).toList();
      await _prefs.setStringList(_alertsKey, jsonList);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Read - Get all alerts
  Future<List<WeatherAlertModel>> getAllAlerts() async {
    try {
      final jsonList = _prefs.getStringList(_alertsKey) ?? [];
      return jsonList
          .map((json) => WeatherAlertModel.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Read - Get active alerts
  Future<List<WeatherAlertModel>> getActiveAlerts() async {
    final alerts = await getAllAlerts();
    return alerts.where((a) => a.isActive).toList();
  }

  // Read - Get alerts for city
  Future<List<WeatherAlertModel>> getAlertsForCity(String cityName) async {
    final alerts = await getAllAlerts();
    return alerts
        .where((a) => a.cityName.toLowerCase() == cityName.toLowerCase())
        .toList();
  }

  // Update - Update an alert
  Future<bool> updateAlert(WeatherAlertModel alert) async {
    try {
      final alerts = await getAllAlerts();
      final index = alerts.indexWhere((a) => a.id == alert.id);

      if (index == -1) return false;

      alerts[index] = alert;
      final jsonList = alerts.map((a) => jsonEncode(a.toJson())).toList();
      await _prefs.setStringList(_alertsKey, jsonList);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Delete - Remove an alert
  Future<bool> removeAlert(String alertId) async {
    try {
      final alerts = await getAllAlerts();
      final originalLength = alerts.length;
      alerts.removeWhere((a) => a.id == alertId);

      if (alerts.length == originalLength) return false;

      final jsonList = alerts.map((a) => jsonEncode(a.toJson())).toList();
      await _prefs.setStringList(_alertsKey, jsonList);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Clear all alerts
  Future<bool> clearAllAlerts() async {
    try {
      await _prefs.remove(_alertsKey);
      return true;
    } catch (e) {
      return false;
    }
  }
}
