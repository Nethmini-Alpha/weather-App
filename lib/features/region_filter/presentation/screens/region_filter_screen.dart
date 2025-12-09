import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/region_filter_provider.dart';
import '../../../current_weather/state/weather_provider.dart';
import '../../../forecast/state/forecast_provider.dart';
import '../../../alerts/state/alerts_provider.dart';

class RegionFilterScreen extends StatefulWidget {
  const RegionFilterScreen({super.key});

  @override
  State<RegionFilterScreen> createState() => _RegionFilterScreenState();
}

class _RegionFilterScreenState extends State<RegionFilterScreen> {
  @override
  Widget build(BuildContext context) {
    final regionProvider = context.watch<RegionFilterProvider>();
    final allRegions = regionProvider.getAllRegions();

    return Scaffold(
      backgroundColor: const Color(0xFF1a1b3f),
      appBar: AppBar(
        title: const Text(
          'Filter by Region',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF2a2d5f),
        elevation: 0,
        actions: [
          if (regionProvider.selectedRegion != null)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                regionProvider.clearFilter();
              },
              tooltip: 'Clear filter',
            ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Region selection cards grid
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.2,
                  ),
                  itemCount: allRegions.length,
                  itemBuilder: (context, index) {
                    final region = allRegions[index];
                    final isSelected = regionProvider.selectedRegion == region;
                    final emoji = regionProvider.getRegionEmoji(region);

                    return GestureDetector(
                      onTap: () {
                        regionProvider.setRegion(region);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? LinearGradient(
                                  colors: [
                                    Colors.cyan[700]!,
                                    Colors.blue[800]!,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : LinearGradient(
                                  colors: [
                                    Colors.purple[700]!,
                                    Colors.indigo[700]!,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                          borderRadius: BorderRadius.circular(16),
                          border: isSelected
                              ? Border.all(color: Colors.cyan[400]!, width: 2)
                              : Border.all(
                                  color: Colors.purple[900]!,
                                  width: 1,
                                ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(emoji, style: const TextStyle(fontSize: 36)),
                              const SizedBox(height: 4),
                              Text(
                                region,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                // Show cities for selected region
                if (regionProvider.selectedRegion != null) ...[
                  Text(
                    'Cities in ${regionProvider.selectedRegion}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: regionProvider.filteredCities.map((city) {
                      return GestureDetector(
                        onTap: () {
                          _searchCity(context, city);
                        },
                        child: Chip(
                          label: Text(
                            city,
                            style: const TextStyle(color: Colors.white),
                          ),
                          backgroundColor: Colors.cyan[700],
                          avatar: const Icon(
                            Icons.location_on,
                            size: 18,
                            color: Colors.white,
                          ),
                          onDeleted: null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _searchRandomCity(context);
                      },
                      icon: const Icon(Icons.shuffle),
                      label: const Text('Random City in Region'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyan[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.purple[700]!, Colors.indigo[700]!],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.purple[900]!, width: 1),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.public, size: 48, color: Colors.cyan[400]),
                          const SizedBox(height: 12),
                          const Text(
                            'Select a region to view available cities',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _searchCity(BuildContext context, String city) {
    final weatherProvider = context.read<WeatherProvider>();
    final forecastProvider = context.read<ForecastProvider>();
    final alertsProvider = context.read<AlertsProvider>();

    // Fetch current weather
    weatherProvider.fetchWeatherForCity(city);

    // Fetch forecast
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        forecastProvider.fetchForecastByCity(city);
      }
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted && context.mounted) {
        if (weatherProvider.weather != null) {
          alertsProvider.checkWeatherAndGenerateAlerts(
            weatherProvider.weather!,
            city,
          );
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Fetched weather for $city'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }

  void _searchRandomCity(BuildContext context) {
    final regionProvider = context.read<RegionFilterProvider>();

    if (regionProvider.filteredCities.isEmpty) return;

    final citiesList = List<String>.from(regionProvider.filteredCities);
    citiesList.shuffle();
    _searchCity(context, citiesList.first);
  }
}
