import 'package:flutter/foundation.dart';
import '../../../core/constants/regions.dart';

class RegionFilterProvider extends ChangeNotifier {
  String? _selectedRegion;
  String? _selectedCountry;
  String? _selectedCity;

  String? get selectedRegion => _selectedRegion;
  String? get selectedCountry => _selectedCountry;
  String? get selectedCity => _selectedCity;

  List<String> _filteredCities = [];
  List<String> get filteredCities => _filteredCities;

  void setRegion(String? region) {
    _selectedRegion = region;
    _selectedCountry = null;
    _selectedCity = null;
    if (region != null) {
      _filteredCities = RegionData.getAllCitiesForRegion(region);
    } else {
      _filteredCities = [];
    }
    notifyListeners();
  }

  void setCountry(String? country) {
    _selectedCountry = country;
    _selectedCity = null;
    if (_selectedRegion != null && country != null) {
      _filteredCities = RegionData.getCitiesForCountry(
        _selectedRegion!,
        country,
      );
    } else {
      _filteredCities = [];
    }
    notifyListeners();
  }

  void setCity(String? city) {
    _selectedCity = city;
    notifyListeners();
  }

  void clearFilter() {
    _selectedRegion = null;
    _selectedCountry = null;
    _selectedCity = null;
    _filteredCities = [];
    notifyListeners();
  }

  List<String> getAllRegions() {
    return RegionData.getAllRegions();
  }

  List<String> getCountriesForRegion(String region) {
    return RegionData.getCountriesForRegion(region);
  }

  List<String> getCitiesForCountry(String region, String country) {
    return RegionData.getCitiesForCountry(region, country);
  }

  String getRegionEmoji(String region) {
    return RegionData.getRegionEmoji(region);
  }
}
