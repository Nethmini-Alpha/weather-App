import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/current_weather/state/weather_provider.dart';
import 'features/forecast/state/forecast_provider.dart';
import 'features/favorites/state/favorites_provider.dart';
import 'features/alerts/state/alerts_provider.dart';
import 'features/settings/state/settings_provider.dart';
import 'features/region_filter/state/region_filter_provider.dart';
import 'presentation/screens/home_screen.dart';

void main() {
  runApp(const WeatherCastApp());
}
class WeatherCastApp extends StatelessWidget {
  const WeatherCastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WeatherProvider()),
        ChangeNotifierProvider(create: (_) => ForecastProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => AlertsProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => RegionFilterProvider()),
      ],
      child: MaterialApp(
        title: 'WeatherCast',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        home: const HomeScreen(),
      ),
    );
  }
}
