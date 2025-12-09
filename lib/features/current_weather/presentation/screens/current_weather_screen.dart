import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weathercast/core/constants/regions.dart';
import 'package:weathercast/core/utils/weather_ui_helper.dart';
import '../../state/weather_provider.dart';
import '../../../favorites/state/favorites_provider.dart';
import '../../../favorites/models/favorite_city_model.dart';
import '../../../alerts/state/alerts_provider.dart';
import '../../../settings/state/settings_provider.dart';

class CurrentWeatherScreen extends StatefulWidget {
  const CurrentWeatherScreen({super.key});

  @override
  State<CurrentWeatherScreen> createState() => _CurrentWeatherScreenState();
}

class _CurrentWeatherScreenState extends State<CurrentWeatherScreen> {
  final TextEditingController _cityController = TextEditingController();
  String? _selectedRegion = 'All';

  @override
  void initState() {
    super.initState();
   
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final weatherProvider = context.read<WeatherProvider>();
      final alertsProvider = context.read<AlertsProvider>();

      weatherProvider.fetchWeatherForCurrentLocation().then((_) {
     
        if (mounted && weatherProvider.weather != null) {
          alertsProvider.checkWeatherAndGenerateAlerts(
            weatherProvider.weather!,
            weatherProvider.weather!.cityName,
          );
       
          if (mounted) {
            _cityController.text = weatherProvider.weather!.cityName;
            setState(() {
              _selectedRegion = 'All';
            });
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weatherProvider = context.watch<WeatherProvider>();
    final favoritesProvider = context.watch<FavoritesProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

   
    final bgGradient = weatherProvider.weather != null && isDarkMode
        ? WeatherUIHelper.getWeatherBackgroundGradient(
            weatherProvider.weather!.mainCondition,
          )
        : (isDarkMode
              ? [const Color(0xFF1a1b3f), const Color(0xFF2a2d5f)]
              : [Colors.grey[50]!, Colors.grey[100]!]);

    return Scaffold(
      backgroundColor: bgGradient.first,
      appBar: AppBar(
        title: const Text(
          'WeatherCast',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: bgGradient.first,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: bgGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search row
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _cityController,
                        decoration: InputDecoration(
                          labelText: 'Enter city name',
                          labelStyle: const TextStyle(color: Colors.white70),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.white30),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.white30),
                          ),
                          prefixIcon: const Icon(
                            Icons.location_on,
                            color: Colors.white70,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          filled: true,
                          fillColor: const Color(0xFF2a2d5f),
                        ),
                        style: const TextStyle(color: Colors.white),
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _search(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () => _search(context),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.purple[300],
                        foregroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(Icons.location_on),
                      onPressed: () => _refreshLocation(context),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.cyan[300],
                        foregroundColor: Colors.white,
                      ),
                      tooltip: 'Get current location',
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Region filter dropdown
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white30),
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFF2a2d5f),
                  ),
                  child: DropdownButton<String>(
                    isExpanded: true,
                    hint: const Text(
                      '🌍 Filter by Region',
                      style: TextStyle(color: Colors.white70),
                    ),
                    underline: const SizedBox(),
                    dropdownColor: const Color(0xFF2a2d5f),
                    value: _selectedRegion,
                    items: <DropdownMenuItem<String>>[
                      const DropdownMenuItem(
                        value: 'All',
                        child: Text(
                          'All Regions',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      const DropdownMenuItem(
                        value: 'Asia',
                        child: Text(
                          'Asia',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      const DropdownMenuItem(
                        value: 'Europe',
                        child: Text(
                          'Europe',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      const DropdownMenuItem(
                        value: 'Americas',
                        child: Text(
                          'Americas',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      const DropdownMenuItem(
                        value: 'Africa',
                        child: Text(
                          'Africa',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      const DropdownMenuItem(
                        value: 'Oceania',
                        child: Text(
                          'Oceania',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null && value != 'All') {
                        _showCountriesForRegion(context, value);
                      } else if (value == 'All') {
                        setState(() {
                          _selectedRegion = 'All';
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // Loading state
                if (weatherProvider.isLoading) ...[
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation(Colors.cyan),
                    ),
                  ),
                ] else if (weatherProvider.errorMessage != null) ...[
                  // Error state
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.2),
                      border: Border.all(color: Colors.red[400]!),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.error, color: Colors.red[400]),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                weatherProvider.errorMessage!,
                                style: TextStyle(
                                  color: Colors.red[400],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _refreshLocation(context),
                            icon: const Icon(Icons.location_on),
                            label: const Text('Detect My Location'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.cyan[400],
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (weatherProvider.weather != null) ...[
                  // Main weather display
                  FutureBuilder<bool>(
                    future: favoritesProvider.isFavorite(
                      weatherProvider.weather!.cityName,
                    ),
                    builder: (context, snapshot) {
                      final isFavorite = snapshot.data ?? false;
                      return Column(
                        children: [
                          // Header with city name and favorite button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      weatherProvider.weather!.cityName,
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      weatherProvider.weather!.mainCondition,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: () async {
                                  if (isFavorite) {
                                    await favoritesProvider.removeFavorite(
                                      weatherProvider.weather!.cityName,
                                    );
                                  } else {
                                    await favoritesProvider.addFavorite(
                                      FavoriteCityModel(
                                        cityName:
                                            weatherProvider.weather!.cityName,
                                        country:
                                            weatherProvider.weather!.country,
                                        latitude: 0,
                                        longitude: 0,
                                        addedAt: DateTime.now(),
                                      ),
                                    );
                                  }
                                  setState(() {});
                                },
                                child: Icon(
                                  isFavorite
                                      ? Icons.favorite
                                      : Icons.favorite_outline,
                                  color: isFavorite
                                      ? Colors.red[400]
                                      : Colors.white70,
                                  size: 28,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                    
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: WeatherUIHelper.getWeatherGradient(
                                  weatherProvider.weather!.mainCondition,
                                ),
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: WeatherUIHelper.getWeatherIconColor(
                                    weatherProvider.weather!.mainCondition,
                                  ).withValues(alpha: 0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Temperature',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.white70,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${settingsProvider.convertTemperature(weatherProvider.weather!.temperature).toStringAsFixed(0)}°${settingsProvider.tempUnit}',
                                      style: const TextStyle(
                                        fontSize: 56,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Feels like ${settingsProvider.convertTemperature(weatherProvider.weather!.feelsLike).toStringAsFixed(0)}°${settingsProvider.tempUnit}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                                TweenAnimationBuilder<double>(
                                  tween: Tween(
                                    begin: 0,
                                    end:
                                        weatherProvider.weather!.mainCondition
                                                .toUpperCase() ==
                                            'CLEAR'
                                        ? 360
                                        : 0,
                                  ),
                                  duration: const Duration(seconds: 20),
                                  builder: (context, value, child) {
                                    if (weatherProvider.weather!.mainCondition
                                            .toUpperCase() ==
                                        'CLEAR') {
                                      // Rotation animation only for sun
                                      return Transform.rotate(
                                        angle: value * 3.14159 / 180,
                                        child: child!,
                                      );
                                    } else {
                                      // No animation for other weather
                                      return child!;
                                    }
                                  },
                                  child: Icon(
                                    WeatherUIHelper.getWeatherIcon(
                                      weatherProvider.weather!.mainCondition,
                                      temperature:
                                          weatherProvider.weather!.temperature,
                                    ),
                                    size: 80,
                                    color: WeatherUIHelper.getWeatherIconColor(
                                      weatherProvider.weather!.mainCondition,
                                      temperature:
                                          weatherProvider.weather!.temperature,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Details grid
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 1.3,
                            children: [
                              _weatherDetailCard(
                                icon: Icons.water_drop,
                                label: 'Humidity',
                                value: '${weatherProvider.weather!.humidity}%',
                                gradient: [
                                  Colors.blue[400]!,
                                  Colors.blue[600]!,
                                ],
                              ),
                              _weatherDetailCard(
                                icon: Icons.air,
                                label: 'Wind Speed',
                                value:
                                    '${weatherProvider.weather!.windSpeed.toStringAsFixed(1)} m/s',
                                gradient: [
                                  Colors.cyan[400]!,
                                  Colors.cyan[600]!,
                                ],
                              ),
                              _weatherDetailCard(
                                icon: Icons.visibility,
                                label: 'Visibility',
                                value:
                                    '${(weatherProvider.weather!.visibility / 1000).toStringAsFixed(1)} km',
                                gradient: [
                                  Colors.purple[400]!,
                                  Colors.purple[600]!,
                                ],
                              ),
                              _weatherDetailCard(
                                icon: Icons.cloud,
                                label: 'Cloudiness',
                                value:
                                    '${weatherProvider.weather!.cloudiness}%',
                                gradient: [
                                  Colors.grey[400]!,
                                  Colors.grey[600]!,
                                ],
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ] else ...[
                  // Initial state
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cloud_off_outlined,
                          size: 64,
                          color: Colors.white30,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Search for a city to view weather',
                          style: TextStyle(fontSize: 16, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _weatherDetailCard({
    required IconData icon,
    required String label,
    required String value,
    required List<Color> gradient,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _search(BuildContext context) {
    FocusScope.of(context).unfocus();
    final cityName = _cityController.text;
    final weatherProvider = context.read<WeatherProvider>();
    final alertsProvider = context.read<AlertsProvider>();

    weatherProvider.fetchWeatherForCity(cityName);


    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted && weatherProvider.weather != null) {
        alertsProvider.checkWeatherAndGenerateAlerts(
          weatherProvider.weather!,
          cityName,
        );
      }
    });
  }

  void _refreshLocation(BuildContext context) {
    final weatherProvider = context.read<WeatherProvider>();
    final alertsProvider = context.read<AlertsProvider>();

    weatherProvider.fetchWeatherForCurrentLocation().then((_) {
     
      if (mounted && weatherProvider.weather != null) {
        alertsProvider.checkWeatherAndGenerateAlerts(
          weatherProvider.weather!,
          weatherProvider.weather!.cityName,
        );
     
        if (mounted) {
          _cityController.text = weatherProvider.weather!.cityName;
          setState(() {
            _selectedRegion = 'All';
          });
        }
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('📍 Detecting your location...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showCountriesForRegion(BuildContext context, String region) {
    final countries = RegionData.getCountriesForRegion(region);

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select Country in $region',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: countries.length,
                separatorBuilder: (_, __) =>
                    const Divider(color: Colors.white30),
                itemBuilder: (context, index) {
                  final country = countries[index];
                  return ListTile(
                    title: Text(
                      country,
                      style: const TextStyle(color: Colors.white),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward,
                      color: Colors.white70,
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _showCitiesForCountry(context, region, country);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCitiesForCountry(
    BuildContext context,
    String region,
    String country,
  ) {
    final cities = RegionData.getCitiesForCountry(region, country);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.9,
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Cities in $country',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.8,
                  ),
                  itemCount: cities.length,
                  itemBuilder: (context, index) {
                    final city = cities[index];
                    return ElevatedButton(
                      onPressed: () {
                        _cityController.text = city;
                        _search(context);
                        Navigator.pop(context);
                        // Reset region dropdown after selection
                        setState(() {
                          _selectedRegion = 'All';
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple[600],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                      ),
                      child: Text(
                        city,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
