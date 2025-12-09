import 'package:flutter/foundation.dart';
import 'package:weathercast/features/forecast/models/forecast_weather_model.dart';
import '../../current_weather/weather_api_service.dart';

class ForecastProvider extends ChangeNotifier {
  final WeatherApiService _apiService = WeatherApiService();

  List<ForecastWeatherModel> _forecast = [];
  List<ForecastWeatherModel> get forecast => _forecast;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchForecastByCity(String cityName) async {
    if (cityName.trim().isEmpty) {
      _errorMessage = 'Please enter a city name.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _apiService.getForecastByCity(cityName.trim());
      _forecast = result;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _forecast = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchForecastByCoordinates(double lat, double lon) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _apiService.getForecastByCoordinates(lat, lon);
      _forecast = result;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _forecast = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

 
  List<ForecastWeatherModel> getDailyForecasts() {
    final Map<String, ForecastWeatherModel> dailyMap = {};

    for (var forecast in _forecast) {
      final dateKey =
          '${forecast.dateTime.year}-${forecast.dateTime.month.toString().padLeft(2, '0')}-${forecast.dateTime.day.toString().padLeft(2, '0')}';

      if (!dailyMap.containsKey(dateKey)) {
        dailyMap[dateKey] = forecast;
      } else {
       
        final current = dailyMap[dateKey]!;
        if ((forecast.dateTime.hour - 12).abs() <
            (current.dateTime.hour - 12).abs()) {
          dailyMap[dateKey] = forecast;
        }
      }
    }

    return dailyMap.values.toList();
  }
}
