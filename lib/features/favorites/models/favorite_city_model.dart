class FavoriteCityModel {
  final String cityName;
  final String country;
  final double latitude;
  final double longitude;
  final DateTime addedAt;

  FavoriteCityModel({
    required this.cityName,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.addedAt,
  });

  factory FavoriteCityModel.fromJson(Map<String, dynamic> json) {
    return FavoriteCityModel(
      cityName: json['cityName'] as String,
      country: json['country'] as String,
      latitude: json['latitude'] as double,
      longitude: json['longitude'] as double,
      addedAt: DateTime.parse(json['addedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'cityName': cityName,
    'country': country,
    'latitude': latitude,
    'longitude': longitude,
    'addedAt': addedAt.toIso8601String(),
  };
}
