class ForecastWeatherModel {
  final DateTime dateTime;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final String description;
  final String mainCondition;
  final double rainProbability;
  final int cloudiness;

  ForecastWeatherModel({
    required this.dateTime,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.mainCondition,
    required this.rainProbability,
    required this.cloudiness,
  });

  factory ForecastWeatherModel.fromJson(Map<String, dynamic> json) {
    return ForecastWeatherModel(
      dateTime: DateTime.fromMillisecondsSinceEpoch(
        (json['dt'] as int? ?? 0) * 1000,
      ),
      temperature: (json['main']?['temp'] as num? ?? 0).toDouble(),
      feelsLike: (json['main']?['feels_like'] as num? ?? 0).toDouble(),
      humidity: json['main']?['humidity'] as int? ?? 0,
      windSpeed: (json['wind']?['speed'] as num? ?? 0).toDouble(),
      description: (json['weather'] as List?)?.isNotEmpty ?? false
          ? (json['weather'][0]['description'] as String? ?? 'N/A')
          : 'N/A',
      mainCondition: (json['weather'] as List?)?.isNotEmpty ?? false
          ? json['weather'][0]['main'] as String? ?? 'Unknown'
          : 'Unknown',
      rainProbability: (json['pop'] as num? ?? 0).toDouble(),
      cloudiness: json['clouds']?['all'] as int? ?? 0,
    );
  }
}
