import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/settings_provider.dart';

class SettingsScreenModal extends StatefulWidget {
  final ScrollController scrollController;

  const SettingsScreenModal({super.key, required this.scrollController});

  @override
  State<SettingsScreenModal> createState() => _SettingsScreenModalState();
}

class _SettingsScreenModalState extends State<SettingsScreenModal> {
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

    return ListView(
      controller: widget.scrollController,
      shrinkWrap: true,
      padding: const EdgeInsets.all(16),
      children: [
        // Title
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Text(
            'Settings',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),

        // Temperature Unit
        Card(
          child: ListTile(
            leading: const Icon(Icons.thermostat),
            title: const Text('Temperature Unit'),
            subtitle: Text(
              settingsProvider.tempUnit == 'C'
                  ? 'Celsius (°C)'
                  : 'Fahrenheit (°F)',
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
        Card(
          child: ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Enable Notifications'),
            subtitle: const Text('Get alerts for weather updates'),
            trailing: Switch(
              value: settingsProvider.notificationsEnabled,
              onChanged: (bool value) {
                context.read<SettingsProvider>().setNotificationsEnabled(value);
              },
            ),
          ),
        ),
        const SizedBox(height: 32),

        // About Section
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue[100],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'About WeatherCast',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Version 1.0.0',
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
              const SizedBox(height: 8),
              Text(
                'WeatherCast is a Flutter application that provides real-time weather information using the OpenWeatherMap API.',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
