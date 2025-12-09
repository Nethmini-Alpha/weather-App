import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../models/favorite_city_model.dart';

class FavoritesRepository {
  static const String _favoritesKey = 'favorite_cities';
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Create - Add a favorite city
  Future<bool> addFavorite(FavoriteCityModel city) async {
    try {
      final favorites = await getAllFavorites();

      // Check if city already exists
      final exists = favorites.any(
        (c) => c.cityName.toLowerCase() == city.cityName.toLowerCase(),
      );
      if (exists) return false;

      favorites.add(city);
      final jsonList = favorites.map((c) => jsonEncode(c.toJson())).toList();
      await _prefs.setStringList(_favoritesKey, jsonList);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Read - Get all favorites
  Future<List<FavoriteCityModel>> getAllFavorites() async {
    try {
      final jsonList = _prefs.getStringList(_favoritesKey) ?? [];
      return jsonList
          .map((json) => FavoriteCityModel.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Read - Check if city is favorite
  Future<bool> isFavorite(String cityName) async {
    final favorites = await getAllFavorites();
    return favorites.any(
      (c) => c.cityName.toLowerCase() == cityName.toLowerCase(),
    );
  }

  // Update - Update a favorite city
  Future<bool> updateFavorite(FavoriteCityModel city) async {
    try {
      final favorites = await getAllFavorites();
      final index = favorites.indexWhere(
        (c) => c.cityName.toLowerCase() == city.cityName.toLowerCase(),
      );

      if (index == -1) return false;

      favorites[index] = city;
      final jsonList = favorites.map((c) => jsonEncode(c.toJson())).toList();
      await _prefs.setStringList(_favoritesKey, jsonList);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Delete - Remove a favorite city
  Future<bool> removeFavorite(String cityName) async {
    try {
      final favorites = await getAllFavorites();
      final originalLength = favorites.length;
      favorites.removeWhere(
        (c) => c.cityName.toLowerCase() == cityName.toLowerCase(),
      );

      if (favorites.length == originalLength) return false;

      final jsonList = favorites.map((c) => jsonEncode(c.toJson())).toList();
      await _prefs.setStringList(_favoritesKey, jsonList);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Delete all favorites
  Future<bool> clearAllFavorites() async {
    try {
      await _prefs.remove(_favoritesKey);
      return true;
    } catch (e) {
      return false;
    }
  }

  
  Future<void> seedDummyData() async {
    try {
      final favorites = await getAllFavorites();

      // Only seed if favorites list is empty
      if (favorites.isEmpty) {
        // Add first demo city: Tokyo
        await addFavorite(
          FavoriteCityModel(
            cityName: 'Tokyo',
            country: 'Japan',
            latitude: 35.6762,
            longitude: 139.6503,
            addedAt: DateTime.now(),
          ),
        );

        // Add second demo city: London
        await addFavorite(
          FavoriteCityModel(
            cityName: 'London',
            country: 'United Kingdom',
            latitude: 51.5074,
            longitude: -0.1278,
            addedAt: DateTime.now(),
          ),
        );
      }
    } catch (e) {
      // Silent fail - don't disrupt app startup
    }
  }
}
