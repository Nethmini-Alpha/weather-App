import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/alerts_provider.dart';

// Helper widget for threshold items
class _AlertThresholdItem extends StatelessWidget {
  final String label;
  final String value;

  const _AlertThresholdItem(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Colors.white70),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.purple[600],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Alert card widget
class _AlertCard extends StatelessWidget {
  final dynamic alert;

  const _AlertCard({required this.alert});

  Color getAlertColor(String type) {
    switch (type) {
      case 'high_temp':
        return Colors.red;
      case 'low_temp':
        return Colors.blue;
      case 'rain':
        return Colors.teal;
      case 'wind':
        return Colors.orange;
      case 'thunderstorm':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData getAlertIcon(String type) {
    switch (type) {
      case 'high_temp':
        return Icons.local_fire_department;
      case 'low_temp':
        return Icons.ac_unit;
      case 'rain':
        return Icons.cloud_queue;
      case 'wind':
        return Icons.air;
      case 'thunderstorm':
        return Icons.flash_on;
      default:
        return Icons.notifications;
    }
  }

  @override
  Widget build(BuildContext context) {
    final alertsProvider = context.read<AlertsProvider>();
    final color = getAlertColor(alert.alertType);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple[700]!, Colors.indigo[700]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alert.cityName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          alert.alertType.replaceAll('_', ' ').toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            color: color.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (alert.isActive)
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        await alertsProvider.removeAlert(alert.id);
                      },
                      color: Colors.red[400],
                      tooltip: 'Remove alert',
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Container(height: 1, color: Colors.white30),
              const SizedBox(height: 8),
          
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      getAlertIcon(alert.alertType),
                      color: color.withValues(alpha: 0.9),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      alert.message,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
           
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '📅 ${alert.createdAt.toString().split('.')[0]}',
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: alert.isActive
                          ? Colors.red.withValues(alpha: 0.2)
                          : Colors.green.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: alert.isActive
                            ? Colors.red[400]!
                            : Colors.green[400]!,
                      ),
                    ),
                    child: Text(
                      alert.isActive ? '⚠️ Active' : '✓ Dismissed',
                      style: TextStyle(
                        fontSize: 12,
                        color: alert.isActive
                            ? Colors.red[300]
                            : Colors.green[300],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AlertsProvider>().init();
      }
    });
  }

  void _showClearDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF2a2d5f)
            : Colors.white,
        title: Text(
          'Clear All Alerts?',
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
          ),
        ),
        content: Text(
          'Are you sure you want to remove all alerts?',
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white70
                : Colors.black54,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.cyan)),
          ),
          TextButton(
            onPressed: () {
              context.read<AlertsProvider>().clearAll();
              Navigator.pop(context);
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alertsProvider = context.watch<AlertsProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Alerts',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        centerTitle: true,
        actions: [
          if (alertsProvider.alerts.where((a) => a.isActive).isNotEmpty)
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
      body: alertsProvider.isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(Colors.cyan),
              ),
            )
          : alertsProvider.alerts.isEmpty
          ? Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.purple[700],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.notifications_none,
                          size: 80,
                          color: Colors.cyan[300],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'No Alerts Yet',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Alerts are generated automatically when weather conditions exceed safety thresholds',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                          height: 1.6,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Alert Triggers',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _AlertThresholdItem('🌡️ High Temperature', '> 35°C'),
                      _AlertThresholdItem('❄️ Low Temperature', '< 0°C'),
                      _AlertThresholdItem('💨 High Wind Speed', '> 50 km/h'),
                      _AlertThresholdItem('🌧️ Heavy Rain', 'Detected'),
                      _AlertThresholdItem('⛈️ Thunderstorm', 'Detected'),
                    ],
                  ),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
              
                if (alertsProvider.alerts
                    .where((a) => a.isActive)
                    .isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '⚠️ Active Alerts (${alertsProvider.alerts.where((a) => a.isActive).length})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...alertsProvider.alerts
                      .where((a) => a.isActive)
                      .map(
                        (alert) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _AlertCard(alert: alert),
                        ),
                      ),
                  const SizedBox(height: 20),
                ],
                // Dismissed alerts section
                if (alertsProvider.alerts
                    .where((a) => !a.isActive)
                    .isNotEmpty) ...[
                  Text(
                    '✓ Dismissed (${alertsProvider.alerts.where((a) => !a.isActive).length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...alertsProvider.alerts
                      .where((a) => !a.isActive)
                      .map(
                        (alert) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _AlertCard(alert: alert),
                        ),
                      ),
                ],
              ],
            ),
    );
  }
}
