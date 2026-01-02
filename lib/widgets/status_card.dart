import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'animated_sensor_icon.dart';

class StatusCard extends StatelessWidget {
  final bool isMonitoring;
  final String statusText;
  final bool isConnected;
  final bool isFaceDown;

  const StatusCard({
    super.key,
    required this.isMonitoring,
    required this.statusText,
    required this.isConnected,
    required this.isFaceDown,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Animated sensor icon
            AnimatedSensorIcon(
              isActive: isMonitoring,
              size: 50.0,
              activeColor: AppTheme.primaryRed,
            ),
            const SizedBox(height: 16),

            // Status text
            Text(
              isMonitoring ? '🛡️ Monitoring gestures…' : 'Monitoring stopped',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: isMonitoring
                    ? AppTheme.primaryRed
                    : theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            // Connection and orientation status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatusIndicator(
                  icon: isConnected ? Icons.wifi : Icons.wifi_off,
                  label: isConnected ? 'Online' : 'Offline',
                  color:
                      isConnected ? AppTheme.successGreen : AppTheme.primaryRed,
                ),
                _buildStatusIndicator(
                  icon: isFaceDown
                      ? Icons.phone_iphone
                      : Icons.stay_current_portrait,
                  label: isFaceDown ? 'Face down' : 'Face up',
                  color: theme.colorScheme.onSurface,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIndicator({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 20,
          color: color,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
