import 'package:flutter/material.dart';
import 'sos_button.dart';
import '../../core/theme.dart';
import '../../services/sos_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _sending = false;
  final SOSService _sosService = SOSService();

  Future<void> _handleSOSPress() async {
    if (_sending) return;

    setState(() => _sending = true);

    // Show loading message
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              SizedBox(width: 12),
              Text('Getting your location...'),
            ],
          ),
          duration: Duration(seconds: 30),
        ),
      );
    }

    try {
      // Get location and generate message
      final result = await _sosService.triggerSOS();

      if (!mounted) return;
      setState(() => _sending = false);

      if (!result.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? 'Failed to get location'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Show dialog to choose SMS or WhatsApp
      _showSOSOptionsDialog(result.message!);
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showSOSOptionsDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.emergency, color: Colors.red, size: 28),
            SizedBox(width: 8),
            Text('Emergency SOS'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose how to send your emergency message:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Text(
                message,
                style: const TextStyle(fontSize: 12),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Note: The message will be pre-filled but not sent automatically.',
              style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.of(context).pop();
              final success = await _sosService.openSMS(message);
              if (!mounted) return;
              if (!success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content:
                        Text('Could not open SMS app. Please try WhatsApp.'),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
            },
            icon: const Icon(Icons.sms, size: 20),
            label: const Text('SMS'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.of(context).pop();
              final success = await _sosService.openWhatsApp(message);
              if (!mounted) return;
              if (!success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Could not open WhatsApp. Please try SMS.'),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
            },
            icon: const Icon(Icons.chat, size: 20),
            label: const Text('WhatsApp'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName = 'User'; // TODO: load from profile/provider
    return Scaffold(
      appBar: AppBar(
        title: const Text('Silent SOS'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Hi, $userName!',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Stay safe. Help is a tap away.',
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),

            // Notifications bar placeholder
            Card(
              child: ListTile(
                leading: const Icon(Icons.notifications_active_outlined),
                title: const Text('No new alerts'),
                subtitle: const Text('You will see alerts from backend here'),
              ),
            ),

            const SizedBox(height: 16),

            // Big SOS button
            Center(
              child: BigSOSButton(
                loading: _sending,
                onPressed: _handleSOSPress,
              ),
            ),

            const SizedBox(height: 24),

            // Quick access cards
            Row(
              children: [
                Expanded(
                    child: _QuickCard(
                        icon: Icons.medical_services_outlined,
                        title: 'First Aid',
                        color: AppColors.primaryRed,
                        onTap: () =>
                            Navigator.pushNamed(context, '/first_aid'))),
                const SizedBox(width: 12),
                Expanded(
                    child: _QuickCard(
                        icon: Icons.map_outlined,
                        title: 'Volunteers',
                        color: AppColors.primaryBlue,
                        onTap: () =>
                            Navigator.pushNamed(context, '/volunteer_map'))),
                const SizedBox(width: 12),
                Expanded(
                    child: _QuickCard(
                        icon: Icons.contacts_outlined,
                        title: 'Contacts',
                        color: AppColors.successGreen,
                        onTap: () =>
                            Navigator.pushNamed(context, '/contacts'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;
  const _QuickCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(icon, size: 28, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
