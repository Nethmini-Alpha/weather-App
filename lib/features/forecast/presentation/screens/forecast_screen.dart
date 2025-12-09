import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/forecast_provider.dart';
import '../../../current_weather/state/weather_provider.dart';
import '../../../alerts/state/alerts_provider.dart';
import '../../../settings/state/settings_provider.dart';
import '../../../../core/utils/weather_ui_helper.dart';
import '../../../../core/utils/date_time_formatter.dart';

class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  final TextEditingController _cityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initializeForecast();
      }
    });
  }

  void _initializeForecast() {
    final weatherProvider = context.read<WeatherProvider>();
    final forecastProvider = context.read<ForecastProvider>();

    // If current weather is loaded, use that city; otherwise use default
    final cityToForecast = weatherProvider.weather?.cityName ?? 'New York';

    _cityController.text = cityToForecast;
    forecastProvider.fetchForecastByCity(cityToForecast);
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final forecastProvider = context.watch<ForecastProvider>();
    final weatherProvider = context.watch<WeatherProvider>();

    // Auto-sync forecast when weather changes
    if (weatherProvider.weather != null &&
        _cityController.text != weatherProvider.weather!.cityName) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _cityController.text = weatherProvider.weather!.cityName;
          forecastProvider.fetchForecastByCity(
            weatherProvider.weather!.cityName,
          );
        }
      });
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          '5-Day Forecast',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
            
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
                ],
              ),
              const SizedBox(height: 24),

              if (forecastProvider.isLoading) ...[
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(Colors.cyan),
                  ),
                ),
              ] else if (forecastProvider.errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.2),
                    border: Border.all(color: Colors.red[400]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error, color: Colors.red[400]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          forecastProvider.errorMessage!,
                          style: TextStyle(
                            color: Colors.red[400],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (forecastProvider.forecast.isNotEmpty) ...[
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: forecastProvider.getDailyForecasts().length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final forecast = forecastProvider
                        .getDailyForecasts()[index];
                    final color = WeatherUIHelper.getWeatherColor(
                      forecast.mainCondition,
                    );

                    return _AnimatedForecastCard(
                      index: index,
                      forecast: forecast,
                      color: color,
                    );
                  },
                ),
              ] else ...[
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
                        'Search for a city to view forecast',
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
    );
  }

  void _search(BuildContext context) {
    FocusScope.of(context).unfocus();
    final cityName = _cityController.text;
    final forecastProvider = context.read<ForecastProvider>();
    final alertsProvider = context.read<AlertsProvider>();

    forecastProvider.fetchForecastByCity(cityName);

    // Trigger automatic alert generation for forecast data
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        final dailyForecasts = forecastProvider.getDailyForecasts();
        if (dailyForecasts.isNotEmpty) {
          // Check the first day's forecast for alerts
          final todayForecast = dailyForecasts.first;
          alertsProvider.checkForecastAndGenerateAlerts(
            todayForecast,
            cityName,
          );
        }
      }
    });
  }
}

class _ForecastDetailTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _ForecastDetailTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 18, color: Colors.cyan[400]),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedForecastCard extends StatefulWidget {
  final int index;
  final dynamic forecast;
  final Color color;

  const _AnimatedForecastCard({
    required this.index,
    required this.forecast,
    required this.color,
  });

  @override
  State<_AnimatedForecastCard> createState() => _AnimatedForecastCardState();
}

class _AnimatedForecastCardState extends State<_AnimatedForecastCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.5, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // Stagger animations based on index
    Future.delayed(Duration(milliseconds: widget.index * 150), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.95, end: 1.0).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeOut),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple[700]!, Colors.indigo[700]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateTimeFormatter.formatMonthDay(
                              widget.forecast.dateTime,
                            ),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            DateTimeFormatter.formatDayName(
                              widget.forecast.dateTime,
                            ),
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 800),
                        builder: (context, value, child) {
                          return Transform.rotate(
                            angle: value * 0.5,
                            child: Transform.scale(
                              scale: 0.8 + (value * 0.2),
                              child: child,
                            ),
                          );
                        },
                        child: Icon(
                          WeatherUIHelper.getWeatherIcon(
                            widget.forecast.mainCondition,
                            temperature: widget.forecast.temperature,
                          ),
                          size: 40,
                          color: WeatherUIHelper.getWeatherIconColor(
                            widget.forecast.mainCondition,
                            temperature: widget.forecast.temperature,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _ForecastDetailTile(
                        label: 'Temperature',
                        value:
                            '${context.read<SettingsProvider>().convertTemperature(widget.forecast.temperature).toStringAsFixed(1)}°${context.read<SettingsProvider>().tempUnit}',
                        icon: Icons.thermostat,
                      ),
                      _ForecastDetailTile(
                        label: 'Humidity',
                        value: '${widget.forecast.humidity}%',
                        icon: Icons.opacity,
                      ),
                      _ForecastDetailTile(
                        label: 'Wind',
                        value:
                            '${widget.forecast.windSpeed.toStringAsFixed(1)} m/s',
                        icon: Icons.air,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      widget.forecast.description,
                      style: const TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
