import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/weather_model.dart';
import '../../../../core/utils/weather_ui_helper.dart';
import '../../../../core/utils/date_time_formatter.dart';
import '../../../settings/state/settings_provider.dart';

class WeatherCard extends StatefulWidget {
  final WeatherModel weather;
  final bool isFavorite;
  final VoidCallback onFavoritePressed;

  const WeatherCard({
    super.key,
    required this.weather,
    required this.isFavorite,
    required this.onFavoritePressed,
  });

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _floatController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();

    // Scale animation for card entry
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    // Float animation for weather icon
    _floatController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);
    _floatAnimation = Tween<double>(begin: 0, end: 15).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    _scaleController.forward();
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = WeatherUIHelper.getWeatherColor(widget.weather.mainCondition);

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Card(
        elevation: 8,
        margin: const EdgeInsets.only(top: 16),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: 0.3),
                color.withValues(alpha: 0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // City name and favorite button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.weather.cityName,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.weather.country,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    ScaleTransition(
                      scale: Tween<double>(begin: 1, end: 1.2).animate(
                        CurvedAnimation(
                          parent: _floatController,
                          curve: Curves.easeInOut,
                        ),
                      ),
                      child: IconButton(
                        icon: Icon(
                          widget.isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: widget.isFavorite ? Colors.red : Colors.grey,
                          size: 28,
                        ),
                        onPressed: widget.onFavoritePressed,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Temperature and icon with animations
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            return AnimatedBuilder(
                              animation: _floatAnimation,
                              builder: (context, child) {
                                return Transform.scale(
                                  scale: 1.0 + (_floatAnimation.value / 500),
                                  child: Text(
                                    '${convertedTemp.toStringAsFixed(1)}$unit',
                                    style: const TextStyle(
                                      fontSize: 48,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                        Text(
                          widget.weather.description,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                    AnimatedBuilder(
                      animation: _floatAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, -_floatAnimation.value),
                          child: child,
                        );
                      },
                      child: Icon(
                        WeatherUIHelper.getWeatherIcon(
                          widget.weather.mainCondition,
                          temperature: widget.weather.temperature,
                        ),
                        size: 80,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Divider
                Divider(color: Colors.grey[300]),
                const SizedBox(height: 16),

                // Weather details grid with staggered animations
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 8,
                  children: [
                    _AnimatedWeatherDetail(
                      icon: Icons.opacity,
                      label: 'Humidity',
                      value: '${widget.weather.humidity}%',
                      delay: 0,
                      floatController: _floatController,
                    ),
                    _AnimatedWeatherDetail(
                      icon: Icons.air,
                      label: 'Wind',
                      value:
                          '${widget.weather.windSpeed.toStringAsFixed(1)} m/s',
                      delay: 1,
                      floatController: _floatController,
                    ),
                    _AnimatedWeatherDetail(
                      icon: Icons.compress,
                      label: 'Pressure',
                      value: '${widget.weather.pressure} hPa',
                      delay: 2,
                      floatController: _floatController,
                    ),
                    _AnimatedWeatherDetail(
                      icon: Icons.thermostat,
                      label: 'Feels Like',
                      value: '${widget.weather.feelsLike.toStringAsFixed(1)}°C',
                      delay: 3,
                      floatController: _floatController,
                      convertTemp: true,
                    ),
                    _AnimatedWeatherDetail(
                      icon: Icons.visibility,
                      label: 'Visibility',
                      value:
                          '${(widget.weather.visibility / 1000).toStringAsFixed(1)} km',
                      delay: 4,
                      floatController: _floatController,
                    ),
                    _AnimatedWeatherDetail(
                      icon: Icons.cloud,
                      label: 'Cloudiness',
                      value: '${widget.weather.cloudiness}%',
                      delay: 5,
                      floatController: _floatController,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Sunrise and sunset with animations
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _AnimatedSunTime(
                      icon: Icons.wb_twilight,
                      label: 'Sunrise',
                      time: DateTimeFormatter.formatTime(
                        widget.weather.sunrise,
                      ),
                      floatController: _floatController,
                    ),
                    _AnimatedSunTime(
                      icon: Icons.nights_stay,
                      label: 'Sunset',
                      time: DateTimeFormatter.formatTime(widget.weather.sunset),
                      floatController: _floatController,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedWeatherDetail extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final int delay;
  final AnimationController floatController;
  final bool convertTemp;

  const _AnimatedWeatherDetail({
    required this.icon,
    required this.label,
    required this.value,
    required this.delay,
    required this.floatController,
    this.convertTemp = false,
  });

  @override
  Widget build(BuildContext context) {
    final animation =
        Tween<Offset>(begin: const Offset(0, 20), end: Offset.zero).animate(
          CurvedAnimation(
            parent: floatController,
            curve: Interval(delay * 0.1, 1, curve: Curves.easeOut),
          ),
        );

    return SlideTransition(
      position: animation,
      child: FadeTransition(
        opacity: animation.drive(Tween<double>(begin: 0, end: 1)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: Colors.blue[700]),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            if (convertTemp)
              Consumer<SettingsProvider>(
                builder: (context, settingsProvider, _) {
                  final tempStr = value.replaceAll('°C', '').trim();
                  final temp = double.tryParse(tempStr) ?? 0;
                  final converted = settingsProvider.convertTemperature(temp);
                  final unit = settingsProvider.tempUnit == 'C' ? '°C' : '°F';
                  return Text(
                    '${converted.toStringAsFixed(1)}$unit',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  );
                },
              )
            else
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedSunTime extends StatelessWidget {
  final IconData icon;
  final String label;
  final String time;
  final AnimationController floatController;

  const _AnimatedSunTime({
    required this.icon,
    required this.label,
    required this.time,
    required this.floatController,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: floatController,
      builder: (context, child) {
        return Transform.rotate(
          angle: floatController.value * 0.1,
          child: child,
        );
      },
      child: Expanded(
        child: Column(
          children: [
            Icon(icon, color: Colors.orange),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(time, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
