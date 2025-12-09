import 'package:flutter/foundation.dart';
import '../data/repositories/settings_repository.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsRepository _repository = SettingsRepository();

  String _tempUnit = 'C';
  String get tempUnit => _tempUnit;

  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  bool _initialized = false;
  bool get initialized => _initialized;

  SettingsProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      await _repository.init();
      _tempUnit = await _repository.getTempUnit();
      _notificationsEnabled = await _repository.areNotificationsEnabled();
      _initialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing settings: $e');
      _initialized = true;
      notifyListeners();
    }
  }

  Future<void> init() async {
    await _initialize();
  }

  Future<void> setTempUnit(String unit) async {
    await _repository.setTempUnit(unit);
    _tempUnit = unit;
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _repository.setNotificationsEnabled(enabled);
    _notificationsEnabled = enabled;
    notifyListeners();
  }

  double convertTemperature(double celsius) {
    return _repository.convertTemperature(celsius, _tempUnit);
  }

  String formatTemperature(double temperature) {
    return _repository.formatTemperature(temperature, _tempUnit);
  }
}
