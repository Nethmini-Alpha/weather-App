import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/weather_model.dart';
import '../../../../core/utils/weather_ui_helper.dart';
import '../../../settings/state/settings_provider.dart';

class BeautifulWeatherHero extends StatefulWidget {
  final WeatherModel weather;
  final bool isFavorite;
  final VoidCallback onFavoritePressed;

  const BeautifulWeatherHero({
    super.key,
    required this.weather,
    required this.isFavorite,
    required this.onFavoritePressed,
  });

  @override
  State<BeautifulWeatherHero> createState() => _BeautifulWeatherHeroState();
}

class _BeautifulWeatherHeroState extends State<BeautifulWeatherHero>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = WeatherUIHelper.getWeatherColor(widget.weather.mainCondition);
    final icon = WeatherUIHelper.getWeatherIcon(
      widget.weather.mainCondition,
      temperature: widget.weather.temperature,
    );

    return Container(
      height: 420,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.8), color.withValues(alpha: 0.4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Animated background circles
          Positioned(
            top: -50,
            right: -50,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Transform.scale(
                  scale: 0.8 + (_controller.value * 0.4),
                  child: child,
                );
              },
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          // Main content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // City and favorite
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.weather.cityName,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          widget.weather.country,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    ScaleTransition(
                      scale: Tween<double>(begin: 1, end: 1.2).animate(
                        CurvedAnimation(
                          parent: _controller,
                          curve: Curves.easeInOut,
                        ),
                      ),
                      child: IconButton(
                        icon: Icon(
                          widget.isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: Colors.white,
                          size: 32,
                        ),
                        onPressed: widget.onFavoritePressed,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // Large weather icon and temperature
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Consumer<SettingsProvider>(
                          builder: (context, settingsProvider, _) {
                            final convertedTemp = settingsProvider
                                .convertTemperature(widget.weather.temperature);
                            final unit = settingsProvider.tempUnit == 'C'
                                ? '°C'
                                : '°F';
                            return Text(
                              '${convertedTemp.toStringAsFixed(0)}$unit',
                              style: const TextStyle(
                                fontSize: 72,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.weather.description.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, -_controller.value * 20),
                          child: child,
                        );
                      },
                      child: Icon(icon, size: 120, color: Colors.white),
                    ),
                  ],
                ),
                const Spacer(),
                // Additional info row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _InfoBadge(
                      icon: Icons.opacity,
                      label: 'Humidity',
                      value: '${widget.weather.humidity}%',
                    ),
                    _InfoBadge(
                      icon: Icons.air,
                      label: 'Wind',
                      value:
                          '${widget.weather.windSpeed.toStringAsFixed(1)} m/s',
                    ),
                    _InfoBadge(
                      icon: Icons.compress,
                      label: 'Pressure',
                      value: '${widget.weather.pressure} hPa',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoBadge({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
