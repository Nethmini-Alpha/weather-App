import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:weathercast/features/current_weather/weather_api_service.dart';
import '../models/weather_model.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherApiService _apiService = WeatherApiService();

  WeatherModel? _weather;
  WeatherModel? get weather => _weather;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;


  Future<void> fetchWeatherForCurrentLocation() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
 
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
   
        _errorMessage =
            'Location permission denied. Please enable location services to auto-detect your weather, or search for a city manually.';
        _weather = null;
        _isLoading = false;
        notifyListeners();
        return;
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        try {
       
          bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
          if (!serviceEnabled) {
            _errorMessage =
                'Location services are disabled. Please enable them to auto-detect your weather, or search for a city manually.';
            _weather = null;
            _isLoading = false;
            notifyListeners();
            return;
          }

       
          final position =
              await Geolocator.getCurrentPosition(
                desiredAccuracy: LocationAccuracy.medium,
                timeLimit: const Duration(seconds: 15),
              ).timeout(
                const Duration(seconds: 15),
                onTimeout: () {
                  throw Exception(
                    'Location request timed out. Please try again or search for a city manually.',
                  );
                },
              );

          final result = await _apiService.getCurrentWeatherByCoordinates(
            position.latitude,
            position.longitude,
          );
          _weather = result;
          _errorMessage = null;
          _isLoading = false;
          notifyListeners();
        } catch (e) {
      
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _weather = null;
          _isLoading = false;
          notifyListeners();
        }
      } else {
        _errorMessage =
            'Location permission not granted. Please enable location access to auto-detect your weather, or search for a city manually.';
        _weather = null;
        _isLoading = false;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _weather = null;
      _isLoading = false;
      notifyListeners();
    }
  }

 
  Future<void> fetchWeatherForCity(String cityName) async {
    if (cityName.trim().isEmpty) {
      _errorMessage = 'Please enter a city name.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _apiService.getCurrentWeatherByCity(cityName.trim());
      _weather = result;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _weather = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
