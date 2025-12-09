class WeatherAlertModel {
  final String id;
  final String cityName;
  final String alertType; // 'high_temp', 'low_temp', 'rain', 'wind'
  final String message;
  final DateTime createdAt;
  final bool isActive;

  WeatherAlertModel({
    required this.id,
    required this.cityName,
    required this.alertType,
    required this.message,
    required this.createdAt,
    required this.isActive,
  });

  factory WeatherAlertModel.fromJson(Map<String, dynamic> json) {
    return WeatherAlertModel(
      id: json['id'] as String,
      cityName: json['cityName'] as String,
      alertType: json['alertType'] as String,
      message: json['message'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isActive: json['isActive'] as bool,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'cityName': cityName,
    'alertType': alertType,
    'message': message,
    'createdAt': createdAt.toIso8601String(),
    'isActive': isActive,
  };
}
