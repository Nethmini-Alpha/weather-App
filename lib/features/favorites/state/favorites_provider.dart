import 'package:flutter/foundation.dart';
import '../data/repositories/favorites_repository.dart';
import '../models/favorite_city_model.dart';

class FavoritesProvider extends ChangeNotifier {
  final FavoritesRepository _repository = FavoritesRepository();

  List<FavoriteCityModel> _favorites = [];
  List<FavoriteCityModel> get favorites => _favorites;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> init() async {
    await _repository.init();
    await _repository.seedDummyData(); // Seed demo data on first launch
    await loadFavorites();
  }

  Future<void> loadFavorites() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _favorites = await _repository.getAllFavorites();
    } catch (e) {
      _errorMessage = 'Failed to load favorites';
      _favorites = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addFavorite(FavoriteCityModel city) async {
    try {
      final success = await _repository.addFavorite(city);
      if (success) {
        await loadFavorites();
        return true;
      }
      _errorMessage = 'City is already in favorites';
      return false;
    } catch (e) {
      _errorMessage = 'Failed to add favorite';
      return false;
    }
  }

  Future<bool> removeFavorite(String cityName) async {
    try {
      final success = await _repository.removeFavorite(cityName);
      if (success) {
        await loadFavorites();
        return true;
      }
      _errorMessage = 'Failed to remove favorite';
      return false;
    } catch (e) {
      _errorMessage = 'Failed to remove favorite';
      return false;
    }
  }

  /// Update an existing favorite city (CRUD: Update)
  Future<bool> updateFavorite(
    String oldCityName,
    FavoriteCityModel updatedCity,
  ) async {
    try {
    
      await _repository.removeFavorite(oldCityName);
  
      final success = await _repository.addFavorite(updatedCity);
      if (success) {
        await loadFavorites();
        return true;
      }
      _errorMessage = 'Failed to update favorite';
      return false;
    } catch (e) {
      _errorMessage = 'Failed to update favorite';
      return false;
    }
  }

  Future<bool> isFavorite(String cityName) async {
    try {
      return await _repository.isFavorite(cityName);
    } catch (e) {
      return false;
    }
  }

  Future<void> clearAll() async {
    try {
      await _repository.clearAllFavorites();
      await loadFavorites();
    } catch (e) {
      _errorMessage = 'Failed to clear favorites';
    }
  }
}
