import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/settings_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SettingsProvider>().init();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Temperature Unit
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple[700]!, Colors.indigo[700]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: const Icon(Icons.thermostat, color: Colors.white),
              title: const Text(
                'Temperature Unit',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                settingsProvider.tempUnit == 'C'
                    ? 'Celsius (°C)'
                    : 'Fahrenheit (°F)',
                style: const TextStyle(color: Colors.white70),
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (String value) {
                  context.read<SettingsProvider>().setTempUnit(value);
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'C',
                    child: Text('Celsius (°C)'),
                  ),
                  const PopupMenuItem<String>(
                    value: 'F',
                    child: Text('Fahrenheit (°F)'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Notifications
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple[600]!, Colors.pink[600]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: const Icon(Icons.notifications, color: Colors.white),
              title: const Text(
                'Enable Notifications',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: const Text(
                'Get alerts for weather updates',
                style: TextStyle(color: Colors.white70),
              ),
              trailing: Switch(
                value: settingsProvider.notificationsEnabled,
                onChanged: (bool value) {
                  context.read<SettingsProvider>().setNotificationsEnabled(
                    value,
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 32),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.cyan[700]!, Colors.blue[800]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'About WeatherCast',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'WeatherCast is a Flutter application that provides real-time weather information using the OpenWeatherMap API.',
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
