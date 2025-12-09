import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weathercast/core/utils/weather_ui_helper.dart';
import '../../state/favorites_provider.dart';
import '../../models/favorite_city_model.dart';
import '../../../current_weather/weather_api_service.dart';
import '../../../current_weather/models/weather_model.dart';
import '../../../alerts/state/alerts_provider.dart';
import '../../../settings/state/settings_provider.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<FavoritesProvider>().loadFavorites();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = context.watch<FavoritesProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Favorite Cities',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        centerTitle: true,
        actions: [
          if (favoritesProvider.favorites.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TextButton(
                onPressed: () => _showClearDialog(context),
                child: const Text(
                  'Clear All',
                  style: TextStyle(color: Colors.red, fontSize: 14),
                ),
              ),
            ),
        ],
      ),
      body: favoritesProvider.isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(Colors.cyan),
              ),
            )
          : favoritesProvider.favorites.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: Colors.white30),
                  const SizedBox(height: 16),
                  const Text(
                    'No favorite cities yet',
                    style: TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add favorites from the weather search',
                    style: TextStyle(fontSize: 14, color: Colors.white54),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: favoritesProvider.favorites.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final favorite = favoritesProvider.favorites[index];
                return _FavoriteCityCard(
                  favorite: favorite,
                  onEdit: () => _showEditDialog(context, favorite),
                  onRemove: () async {
                    await favoritesProvider.removeFavorite(favorite.cityName);
                    if (mounted) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${favorite.cityName} removed from favorites',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    }
                  },
                );
              },
            ),
    );
  }

  void _showClearDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Favorites?'),
        content: const Text(
          'Are you sure you want to remove all favorite cities?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<FavoritesProvider>().clearAll();
              Navigator.pop(context);
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, FavoriteCityModel favorite) {
    final TextEditingController cityController = TextEditingController(
      text: favorite.cityName,
    );
    final TextEditingController countryController = TextEditingController(
      text: favorite.country,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Favorite City'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: cityController,
              decoration: InputDecoration(
                labelText: 'City Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.location_city),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: countryController,
              decoration: InputDecoration(
                labelText: 'Country',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.public),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newCityName = cityController.text.trim();
              final newCountry = countryController.text.trim();

              if (newCityName.isEmpty || newCountry.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please fill all fields')),
                );
                return;
              }

              final updatedFavorite = FavoriteCityModel(
                cityName: newCityName,
                country: newCountry,
                latitude: favorite.latitude,
                longitude: favorite.longitude,
                addedAt: favorite.addedAt,
              );

              final success = await context
                  .read<FavoritesProvider>()
                  .updateFavorite(favorite.cityName, updatedFavorite);

              if (context.mounted) {
                Navigator.pop(context);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Updated to $newCityName, $newCountry'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Failed to update favorite')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[700],
              foregroundColor: Colors.white,
            ),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}

class _FavoriteCityCard extends StatefulWidget {
  final FavoriteCityModel favorite;
  final VoidCallback onRemove;
  final VoidCallback? onEdit;

  const _FavoriteCityCard({
    required this.favorite,
    required this.onRemove,
    this.onEdit,
  });

  @override
  State<_FavoriteCityCard> createState() => _FavoriteCityCardState();
}

class _FavoriteCityCardState extends State<_FavoriteCityCard> {
  late Future<WeatherModel> _weatherFuture;

  @override
  void initState() {
    super.initState();
    _weatherFuture = WeatherApiService().getCurrentWeatherByCity(
      widget.favorite.cityName,
    );

    // Trigger automatic alert generation when weather is loaded
    _weatherFuture.then((weather) {
      if (mounted) {
        context.read<AlertsProvider>().checkWeatherAndGenerateAlerts(
          weather,
          widget.favorite.cityName,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<WeatherModel>(
      future: _weatherFuture,
      builder: (context, snapshot) {
        final weatherGradient = snapshot.hasData
            ? WeatherUIHelper.getWeatherGradient(snapshot.data!.mainCondition)
            : [Colors.purple[700]!, Colors.indigo[700]!];

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: weatherGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: weatherGradient.first.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              // Navigate to weather details or current weather with this city
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.favorite.cityName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            widget.favorite.country,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          if (widget.onEdit != null)
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: widget.onEdit,
                              color: Colors.cyan[300],
                              tooltip: 'Edit favorite',
                            ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: widget.onRemove,
                            color: Colors.red[300],
                            tooltip: 'Remove from favorites',
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (snapshot.connectionState == ConnectionState.waiting) ...[
                    const SizedBox(
                      height: 40,
                      child: Center(
                        child: SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ] else if (snapshot.hasData) ...[
                    const Divider(color: Colors.white30),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${context.read<SettingsProvider>().convertTemperature(snapshot.data!.temperature).toStringAsFixed(1)}°${context.read<SettingsProvider>().tempUnit}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              snapshot.data!.description,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.water_drop,
                                  size: 16,
                                  color: Colors.cyan[300],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Humidity: ${snapshot.data!.humidity}%',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(seconds: 3),
                          curve: Curves.easeInOut,
                          builder: (context, value, child) {
                            return Transform.scale(
                              scale: 0.9 + (value * 0.2),
                              child: child,
                            );
                          },
                          child: Icon(
                            WeatherUIHelper.getWeatherIcon(
                              snapshot.data!.mainCondition,
                              temperature: snapshot.data!.temperature,
                            ),
                            size: 50,
                            color: WeatherUIHelper.getWeatherIconColor(
                              snapshot.data!.mainCondition,
                              temperature: snapshot.data!.temperature,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Text(
                      'Failed to load weather',
                      style: TextStyle(color: Colors.red[200]),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
