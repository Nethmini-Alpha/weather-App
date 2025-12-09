import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../data/repositories/alerts_repository.dart';
import '../models/weather_alert_model.dart';
import '../../current_weather/models/weather_model.dart';

class AlertsProvider extends ChangeNotifier {
  final AlertsRepository _repository = AlertsRepository();

  List<WeatherAlertModel> _alerts = [];
  List<WeatherAlertModel> get alerts => _alerts;

  List<WeatherAlertModel> _activeAlerts = [];
  List<WeatherAlertModel> get activeAlerts => _activeAlerts;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Thresholds for automatic alerts
  static const double highTempThreshold = 35.0; // Celsius
  static const double lowTempThreshold = 0.0; // Celsius
  static const double highWindThreshold = 50.0; // km/h
  static const double rainProbabilityThreshold = 70.0; // percentage

  Future<void> init() async {
    await _repository.init();
    await loadAlerts();
  }

  Future<void> loadAlerts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _alerts = await _repository.getAllAlerts();
      _activeAlerts = await _repository.getActiveAlerts();
    } catch (e) {
      _errorMessage = 'Failed to load alerts';
      _alerts = [];
      _activeAlerts = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createAlert({
    required String cityName,
    required String alertType,
    required String message,
  }) async {
    try {
      final alert = WeatherAlertModel(
        id: const Uuid().v4(),
        cityName: cityName,
        alertType: alertType,
        message: message,
        createdAt: DateTime.now(),
        isActive: true,
      );

      final success = await _repository.addAlert(alert);
      if (success) {
        await loadAlerts();
        return true;
      }
      _errorMessage = 'Failed to create alert';
      return false;
    } catch (e) {
      _errorMessage = 'Failed to create alert';
      return false;
    }
  }

  Future<bool> removeAlert(String alertId) async {
    try {
      final success = await _repository.removeAlert(alertId);
      if (success) {
        await loadAlerts();
        return true;
      }
      _errorMessage = 'Failed to remove alert';
      return false;
    } catch (e) {
      _errorMessage = 'Failed to remove alert';
      return false;
    }
  }

  Future<bool> deactivateAlert(String alertId) async {
    try {
      final alert = _alerts.firstWhere((a) => a.id == alertId);
      final updatedAlert = WeatherAlertModel(
        id: alert.id,
        cityName: alert.cityName,
        alertType: alert.alertType,
        message: alert.message,
        createdAt: alert.createdAt,
        isActive: false,
      );

      final success = await _repository.updateAlert(updatedAlert);
      if (success) {
        await loadAlerts();
        return true;
      }
      _errorMessage = 'Failed to deactivate alert';
      return false;
    } catch (e) {
      _errorMessage = 'Failed to deactivate alert';
      return false;
    }
  }

  Future<void> clearAll() async {
    try {
      await _repository.clearAllAlerts();
      await loadAlerts();
    } catch (e) {
      _errorMessage = 'Failed to clear alerts';
    }
  }

  Future<void> checkWeatherAndGenerateAlerts(
    WeatherModel weather,
    String cityName,
  ) async {
    try {
      // Check for high temperature alert
      if (weather.temperature > highTempThreshold) {
        await _createAutoAlert(
          cityName: cityName,
          alertType: 'high_temp',
          temperature: weather.temperature,
          description: 'High temperature warning',
        );
      }

      // Check for low temperature alert
      if (weather.temperature < lowTempThreshold) {
        await _createAutoAlert(
          cityName: cityName,
          alertType: 'low_temp',
          temperature: weather.temperature,
          description: 'Low temperature warning',
        );
      }

      // Check for high wind speed alert
      if (weather.windSpeed > highWindThreshold) {
        await _createAutoAlert(
          cityName: cityName,
          alertType: 'wind',
          windSpeed: weather.windSpeed,
          description: 'High wind speed warning',
        );
      }

      // Check for rainy weather alert
      if (weather.description.toLowerCase().contains('rain')) {
        await _createAutoAlert(
          cityName: cityName,
          alertType: 'rain',
          description: 'Rainy weather detected',
        );
      }

      // Check for thunderstorm
      if (weather.description.toLowerCase().contains('thunderstorm')) {
        await _createAutoAlert(
          cityName: cityName,
          alertType: 'rain',
          description: 'Thunderstorm warning!',
        );
      }
    } catch (e) {
      _errorMessage = 'Failed to check weather conditions';
    }
  }

  Future<void> checkForecastAndGenerateAlerts(
    dynamic forecast,
    String cityName,
  ) async {
    try {
      // Handle ForecastWeatherModel
      if (forecast.runtimeType.toString().contains('ForecastWeatherModel')) {
        double temp = forecast.temperature ?? 0;
        double wind = forecast.windSpeed ?? 0;
        String desc = forecast.description ?? '';

        if (temp > highTempThreshold) {
          await _createAutoAlert(
            cityName: cityName,
            alertType: 'high_temp',
            temperature: temp,
            description: 'High temperature warning',
          );
        }

        if (temp < lowTempThreshold) {
          await _createAutoAlert(
            cityName: cityName,
            alertType: 'low_temp',
            temperature: temp,
            description: 'Low temperature warning',
          );
        }

        if (wind > highWindThreshold) {
          await _createAutoAlert(
            cityName: cityName,
            alertType: 'wind',
            windSpeed: wind,
            description: 'High wind speed warning',
          );
        }

        if (desc.toLowerCase().contains('rain')) {
          await _createAutoAlert(
            cityName: cityName,
            alertType: 'rain',
            description: 'Rainy weather in forecast',
          );
        }

        if (desc.toLowerCase().contains('thunderstorm')) {
          await _createAutoAlert(
            cityName: cityName,
            alertType: 'rain',
            description: 'Thunderstorm warning in forecast!',
          );
        }
      }
    } catch (e) {
      _errorMessage = 'Failed to check forecast conditions';
    }
  }

  Future<void> _createAutoAlert({
    required String cityName,
    required String alertType,
    double? temperature,
    double? windSpeed,
    required String description,
  }) async {
    try {
      final existingAlert = _activeAlerts.firstWhere(
        (alert) =>
            alert.cityName == cityName &&
            alert.alertType == alertType &&
            alert.isActive,
        orElse: () => WeatherAlertModel(
          id: '',
          cityName: '',
          alertType: '',
          message: '',
          createdAt: DateTime.now(),
          isActive: false,
        ),
      );

      if (existingAlert.id.isEmpty) {
        String message = description;

        if (temperature != null) {
          message = '$description: ${temperature.toStringAsFixed(1)}°C';
        }
        if (windSpeed != null) {
          message = '$description: ${windSpeed.toStringAsFixed(1)} km/h';
        }

        await createAlert(
          cityName: cityName,
          alertType: alertType,
          message: message,
        );
      }
    } catch (e) {
      _errorMessage = 'Failed to create automatic alert';
    }
  }
}
