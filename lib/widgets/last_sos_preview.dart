import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/sos_event.dart';
import '../theme/app_theme.dart';

class LastSOSPreview extends StatelessWidget {
  final SOSEvent? lastEvent;
  final VoidCallback? onTap;

  const LastSOSPreview({
    super.key,
    this.lastEvent,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (lastEvent == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.history,
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Last SOS Event',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'No SOS events yet',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: InkWell(
        onTap: onTap ?? () => _openLocation(lastEvent!),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.history,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Last SOS Event',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  _buildStatusBadge(lastEvent!.status),
                ],
              ),
              const SizedBox(height: 12),

              // Event type
              Text(
                _getEventTypeText(lastEvent!.triggerType),
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),

              // Timestamp
              Text(
                'Last Alert: ${lastEvent!.detailedTimestamp}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 12),

              // Location link
              InkWell(
                onTap: () => _openLocation(lastEvent!),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 16,
                      color: AppTheme.primaryBlue,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '📍 View Location',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.primaryBlue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(SOSStatus status) {
    Color backgroundColor;
    Color textColor = Colors.white;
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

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

  Future<void> _openLocation(SOSEvent event) async {
    if (event.location != null) {
      final url = Uri.parse(event.mapsUrl);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    }
  }
}

