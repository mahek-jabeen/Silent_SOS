import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/sos_provider.dart';
import '../widgets/custom_app_bar.dart';
import '../theme/app_theme.dart';
import '../models/sos_event.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _isDarkMode = false;

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme,
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'History',
          isDarkMode: _isDarkMode,
          onThemeToggle: _toggleTheme,
        ),
        body: Container(
          decoration: BoxDecoration(
            color: _isDarkMode ? AppTheme.darkGrey : AppTheme.white,
          ),
          child: Consumer<SOSProvider>(
            builder: (context, sosProvider, child) {
              if (sosProvider.history.events.isEmpty) {
                return _buildEmptyState();
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: sosProvider.history.events.length,
                itemBuilder: (context, index) {
                  final event = sosProvider.history.events[index];
                  return _buildHistoryItem(event, index);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  // Empty State Widget
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // History Icon
            Icon(
              Icons.history,
              size: 80,
              color: _isDarkMode
                  ? AppTheme.lightGrey.withValues(alpha: 0.3)
                  : AppTheme.textDark.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 24),

            // Main Text
            Text(
              'No SOS alerts sent yet.',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: _isDarkMode ? AppTheme.lightGrey : AppTheme.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // Subtext
            Text(
              'All events will appear here automatically after an alert is triggered.',
              style: TextStyle(
                fontSize: 16,
                color: _isDarkMode
                    ? AppTheme.lightGrey.withValues(alpha: 0.7)
                    : AppTheme.textDark.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // History Item Widget
  Widget _buildHistoryItem(SOSEvent event, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          onTap: () => _openLocation(event),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row with Timestamp and Status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Timestamp
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 16,
                          color: _isDarkMode
                              ? AppTheme.lightGrey
                              : AppTheme.textDark,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          event.detailedTimestamp,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: _isDarkMode
                                ? AppTheme.lightGrey
                                : AppTheme.textDark,
                          ),
                        ),
                      ],
                    ),
                    // Status Badge
                    _buildStatusBadge(event.status),
                  ],
                ),

                const SizedBox(height: 12),

                // Event Type
                Row(
                  children: [
                    Icon(
                      _getEventTypeIcon(event.triggerType),
                      size: 18,
                      color: AppTheme.primaryBlue,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _getEventTypeText(event.triggerType),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: _isDarkMode
                            ? AppTheme.lightGrey
                            : AppTheme.textDark,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Google Maps Link
                InkWell(
                  onTap: () => _openLocation(event),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 16,
                        color: AppTheme.primaryBlue,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'View Location',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.primaryBlue,
                          decoration: TextDecoration.underline,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.open_in_new,
                        size: 14,
                        color: AppTheme.primaryBlue,
                      ),
                    ],
                  ),
                ),

                // Channels (if available)
                if (event.channels.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: event.channels
                        .map((channel) => _buildChannelChip(channel))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Status Badge Widget
  Widget _buildStatusBadge(SOSStatus status) {
    Color backgroundColor;
    String text;

    switch (status) {
      case SOSStatus.sent:
        backgroundColor = AppTheme.successGreen;
        text = 'Sent';
        break;
      case SOSStatus.failed:
        backgroundColor = AppTheme.primaryRed;
        text = 'Failed';
        break;
      case SOSStatus.pending:
        backgroundColor = Colors.orange;
        text = 'Pending';
        break;
      case SOSStatus.cancelled:
        backgroundColor = Colors.grey;
        text = 'Cancelled';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // Channel Chip Widget
  Widget _buildChannelChip(String channel) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.3)),
      ),
      child: Text(
        channel,
        style: TextStyle(
          color: AppTheme.primaryBlue,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // Event Type Icon
  IconData _getEventTypeIcon(String triggerType) {
    switch (triggerType.toLowerCase()) {
      case 'shake x3':
      case 'shake':
        return Icons.vibration;
      case 'face-down 5s':
      case 'face down':
        return Icons.phone_iphone;
      case 'manual test':
      case 'manual fab':
        return Icons.emergency;
      default:
        return Icons.warning;
    }
  }

  // Event Type Text
  String _getEventTypeText(String triggerType) {
    switch (triggerType.toLowerCase()) {
      case 'shake x3':
      case 'shake':
        return 'Shake Detected';
      case 'face-down 5s':
      case 'face down':
        return 'Flip Detected';
      case 'manual test':
      case 'manual fab':
        return 'Manual Test';
      default:
        return triggerType;
    }
  }

  // Open Location in Google Maps
  Future<void> _openLocation(SOSEvent event) async {
    if (event.location != null) {
      final url = Uri.parse(event.mapsUrl);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open Google Maps'),
              backgroundColor: AppTheme.primaryRed,
            ),
          );
        }
      }
    }
  }
}
