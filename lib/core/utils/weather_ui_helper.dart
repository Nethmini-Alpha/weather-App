import 'package:flutter/material.dart';

class WeatherUIHelper {
  // Get icon based on weather condition and temperature
  static IconData getWeatherIcon(String mainCondition, {double? temperature}) {
    switch (mainCondition.toUpperCase()) {
      case 'THUNDERSTORM':
        return Icons.flash_on;
      case 'DRIZZLE':
        return Icons.grain;
      case 'RAIN':
        return Icons.cloudy_snowing;
      case 'SNOW':
        return Icons.ac_unit;
      case 'CLEAR':
        // If temperature is below 0°C or 32°F, show snowflake instead of sun
        if (temperature != null && temperature < 0) {
          return Icons.ac_unit;
        }
        return Icons.wb_sunny;
      case 'CLOUDS':
        // If temperature is below freezing and cloudy, show snow clouds
        if (temperature != null && temperature < 0) {
          return Icons.cloud_queue;
        }
        return Icons.wb_cloudy;
      case 'MIST':
      case 'SMOKE':
      case 'HAZE':
      case 'DUST':
      case 'FOG':
      case 'SAND':
      case 'ASH':
      case 'SQUALL':
      case 'TORNADO':
        return Icons.cloud;
      default:
        return Icons.wb_sunny;
    }
  }

  // Get gradient colors based on weather condition
  static List<Color> getWeatherGradient(String mainCondition) {
    switch (mainCondition.toUpperCase()) {
      case 'THUNDERSTORM':
        return [Colors.grey[900]!, Colors.indigo[900]!];
      case 'DRIZZLE':
      case 'RAIN':
        return [Colors.blueGrey[900]!, Colors.blue[900]!];
      case 'SNOW':
        return [Colors.blue[100]!, Colors.cyan[100]!];
      case 'CLEAR':
        return [Colors.orange[700]!, Colors.yellow[600]!];
      case 'CLOUDS':
        return [Colors.grey[700]!, Colors.blueGrey[700]!];
      case 'MIST':
      case 'SMOKE':
      case 'HAZE':
      case 'DUST':
      case 'FOG':
      case 'SAND':
      case 'ASH':
      case 'SQUALL':
      case 'TORNADO':
        return [Colors.grey[600]!, Colors.grey[800]!];
      default:
        return [Colors.orange[700]!, Colors.yellow[600]!];
    }
  }

  // Get background gradient that reflects the weather
  static List<Color> getWeatherBackgroundGradient(String mainCondition) {
    switch (mainCondition.toUpperCase()) {
      case 'THUNDERSTORM':
        return [const Color(0xFF0d1b2a), const Color(0xFF1a2332)];
      case 'DRIZZLE':
      case 'RAIN':
        return [const Color(0xFF1a2a3f), const Color(0xFF0d2340)];
      case 'SNOW':
        return [const Color(0xFF2a4a5f), const Color(0xFF1a3a50)];
      case 'CLEAR':
        return [const Color(0xFF1a1b3f), const Color(0xFF2a2d5f)];
      case 'CLOUDS':
        return [const Color(0xFF1a1f3a), const Color(0xFF2a3050)];
      default:
        return [const Color(0xFF1a1b3f), const Color(0xFF2a2d5f)];
    }
  }

  // Get color - basic method from WeatherIconHelper (added for compatibility)
  static Color getWeatherColor(String mainCondition) {
    switch (mainCondition.toLowerCase()) {
      case 'clear':
        return Colors.orange;
      case 'clouds':
        return Colors.grey;
      case 'rain':
      case 'drizzle':
        return Colors.blue;
      case 'thunderstorm':
        return Colors.purple;
      case 'snow':
        return Colors.cyan;
      default:
        return Colors.blueGrey;
    }
  }

  // Get icon color based on weather and temperature
  static Color getWeatherIconColor(
    String mainCondition, {
    double? temperature,
  }) {
    switch (mainCondition.toUpperCase()) {
      case 'THUNDERSTORM':
        return Colors.amber[300]!;
      case 'DRIZZLE':
      case 'RAIN':
        return Colors.cyan[300]!;
      case 'SNOW':
        return Colors.blue[200]!;
      case 'CLEAR':
        // Cold weather uses blue color instead of yellow
        if (temperature != null && temperature < 0) {
          return Colors.blue[200]!;
        }
        return Colors.yellow[400]!;
      case 'CLOUDS':
        return Colors.grey[400]!;
      default:
        return Colors.yellow[400]!;
    }
  }

  // Get description emoji
  static String getWeatherEmoji(String mainCondition) {
    switch (mainCondition.toUpperCase()) {
      case 'THUNDERSTORM':
        return '⛈️';
      case 'DRIZZLE':
        return '🌦️';
      case 'RAIN':
        return '🌧️';
      case 'SNOW':
        return '❄️';
      case 'CLEAR':
        return '☀️';
      case 'CLOUDS':
        return '☁️';
      case 'MIST':
      case 'SMOKE':
      case 'HAZE':
      case 'DUST':
      case 'FOG':
      case 'SAND':
      case 'ASH':
      case 'SQUALL':
      case 'TORNADO':
        return '🌫️';
      default:
        return '🌤️';
    }
  }
}
