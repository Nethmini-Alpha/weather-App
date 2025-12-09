class WeatherModel {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final int pressure;
  final String description;
  final String mainCondition;
  final int visibility;
  final double windSpeed;
  final int windDegree;
  final int cloudiness;
  final DateTime sunrise;
  final DateTime sunset;
  final int timezone;
  final DateTime dateTime;

  WeatherModel({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.pressure,
    required this.description,
    required this.mainCondition,
    required this.visibility,
    required this.windSpeed,
    required this.windDegree,
    required this.cloudiness,
    required this.sunrise,
    required this.sunset,
    required this.timezone,
    required this.dateTime,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      cityName: json['name'] as String? ?? 'Unknown',
      country: json['sys']?['country'] as String? ?? 'Unknown',
      temperature: (json['main']?['temp'] as num? ?? 0).toDouble(),
      feelsLike: (json['main']?['feels_like'] as num? ?? 0).toDouble(),
      tempMin: (json['main']?['temp_min'] as num? ?? 0).toDouble(),
      tempMax: (json['main']?['temp_max'] as num? ?? 0).toDouble(),
      humidity: json['main']?['humidity'] as int? ?? 0,
      pressure: json['main']?['pressure'] as int? ?? 0,
      description: (json['weather'] as List?)?.isNotEmpty ?? false
          ? (json['weather'][0]['description'] as String? ?? 'N/A')
                .replaceFirst(
                  json['weather'][0]['description'][0],
                  (json['weather'][0]['description'] as String)[0]
                      .toUpperCase(),
                )
          : 'N/A',
      mainCondition: (json['weather'] as List?)?.isNotEmpty ?? false
          ? json['weather'][0]['main'] as String? ?? 'Unknown'
          : 'Unknown',
      visibility: json['visibility'] as int? ?? 0,
      windSpeed: (json['wind']?['speed'] as num? ?? 0).toDouble(),
      windDegree: json['wind']?['deg'] as int? ?? 0,
      cloudiness: json['clouds']?['all'] as int? ?? 0,
      sunrise: DateTime.fromMillisecondsSinceEpoch(
        (json['sys']?['sunrise'] as int? ?? 0) * 1000,
      ),
      sunset: DateTime.fromMillisecondsSinceEpoch(
        (json['sys']?['sunset'] as int? ?? 0) * 1000,
      ),
      timezone: json['timezone'] as int? ?? 0,
      dateTime: DateTime.fromMillisecondsSinceEpoch(
        (json['dt'] as int? ?? 0) * 1000,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': cityName,
    'sys': {'country': country},
    'main': {
      'temp': temperature,
      'feels_like': feelsLike,
      'temp_min': tempMin,
      'temp_max': tempMax,
      'humidity': humidity,
      'pressure': pressure,
    },
    'weather': [
      {'main': mainCondition, 'description': description},
    ],
    'visibility': visibility,
    'wind': {'speed': windSpeed, 'deg': windDegree},
    'clouds': {'all': cloudiness},
    'dt': dateTime.millisecondsSinceEpoch ~/ 1000,
    'sunrise': sunrise.millisecondsSinceEpoch ~/ 1000,
    'sunset': sunset.millisecondsSinceEpoch ~/ 1000,
    'timezone': timezone,
  };
}
