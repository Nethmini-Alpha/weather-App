import 'package:dio/dio.dart';
import 'package:weathercast/features/current_weather/models/weather_model.dart';
import 'package:weathercast/features/forecast/models/forecast_weather_model.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';

class WeatherApiService {
  final Dio _dio = DioClient.instance;

  Future<WeatherModel> getCurrentWeatherByCity(String cityName) async {
    try {
      final response = await _dio.get(
        '/weather',
        queryParameters: {
          'q': cityName,
          'appid': ApiConstants.apiKey,
          'units': ApiConstants.defaultUnits,
        },
      );

      return WeatherModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_mapDioErrorToMessage(e));
    } catch (e) {
      throw Exception('Unexpected error, please try again.');
    }
  }

  Future<WeatherModel> getCurrentWeatherByCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      final response = await _dio.get(
        '/weather',
        queryParameters: {
          'lat': latitude,
          'lon': longitude,
          'appid': ApiConstants.apiKey,
          'units': ApiConstants.defaultUnits,
        },
      );

      return WeatherModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_mapDioErrorToMessage(e));
    } catch (e) {
      throw Exception('Unexpected error, please try again.');
    }
  }

  Future<List<ForecastWeatherModel>> getForecastByCity(String cityName) async {
    try {
      final response = await _dio.get(
        '/forecast',
        queryParameters: {
          'q': cityName,
          'appid': ApiConstants.apiKey,
          'units': ApiConstants.defaultUnits,
        },
      );

      final list = response.data['list'] as List? ?? [];
      return list
          .map(
            (item) =>
                ForecastWeatherModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } on DioException catch (e) {
      throw Exception(_mapDioErrorToMessage(e));
    } catch (e) {
      throw Exception('Unexpected error, please try again.');
    }
  }

  Future<List<ForecastWeatherModel>> getForecastByCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      final response = await _dio.get(
        '/forecast',
        queryParameters: {
          'lat': latitude,
          'lon': longitude,
          'appid': ApiConstants.apiKey,
          'units': ApiConstants.defaultUnits,
        },
      );

      final list = response.data['list'] as List? ?? [];
      return list
          .map(
            (item) =>
                ForecastWeatherModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } on DioException catch (e) {
      throw Exception(_mapDioErrorToMessage(e));
    } catch (e) {
      throw Exception('Unexpected error, please try again.');
    }
  }

  String _mapDioErrorToMessage(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Connection timed out. Check your internet connection.';
    }
    if (e.response?.statusCode == 404) {
      return 'City not found. Please check the city name.';
    }
    if (e.response?.statusCode == 401) {
      return 'Invalid API key. Please contact support.';
    }
    return 'Failed to fetch weather data. Please try again.';
  }
}
