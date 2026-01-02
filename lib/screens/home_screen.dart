import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/sos_provider.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/status_card.dart';
import '../widgets/last_sos_preview.dart';
import '../widgets/sos_button.dart';
import '../theme/app_theme.dart';
import '../services/location_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Connectivity _connectivity;
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _connectivity = Connectivity();
    _listenConnectivity();

    // Initialize the SOS provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SOSProvider>().initialize();
    });
  }

  void _listenConnectivity() {
    _connectivity.checkConnectivity().then((result) {
      if (mounted) {
        context.read<SOSProvider>().updateConnectionStatus(
              !result.contains(ConnectivityResult.none),
            );
      }
    });

    _connectivity.onConnectivityChanged.listen((result) {
      if (mounted) {
        context.read<SOSProvider>().updateConnectionStatus(
              !result.contains(ConnectivityResult.none),
            );
      }
    });
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  Future<void> _handleSOSPress() async {
    final locationService = LocationService();

    // Show loading
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Getting your location...')),
      );
    }

    try {
      // Get current location
      debugPrint('SOS: Requesting location...');
      final position = await locationService.getCurrentLocation();
      if (position == null) {
        debugPrint('SOS: Location is null');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'Unable to get location. Please check permissions and GPS.')),
          );
        }
        return;
      }

      debugPrint(
          'SOS: Got location: ${position.latitude}, ${position.longitude}');

      // Generate message
      final mapsUrl = locationService.getMapsUrl(position);
      final message =
          'SOS! I need help urgently. My location: $mapsUrl\n\nPlease help me immediately!';

      debugPrint('SOS: Generated message: $message');

      // Show dialog to choose SMS or WhatsApp
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Send Emergency Alert'),
          content: Text('Message: $message\n\nChoose how to send:'),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                try {
                  final smsUrl =
                      Uri.parse('sms:?body=${Uri.encodeComponent(message)}');
                  if (await canLaunchUrl(smsUrl)) {
                    await launchUrl(smsUrl,
                        mode: LaunchMode.externalApplication);
                  } else {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('SMS app not available')),
                      );
                    }
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error opening SMS: $e')),
                    );
                  }
                }
              },
              child: const Text('SMS'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                try {
                  // For WhatsApp, try the universal link first
                  final whatsappUrl = Uri.parse(
                      'https://wa.me/?text=${Uri.encodeComponent(message)}');
                  if (await canLaunchUrl(whatsappUrl)) {
                    await launchUrl(whatsappUrl,
                        mode: LaunchMode.externalApplication);
                  } else {
                    // Fallback to whatsapp:// scheme
                    final fallbackUrl = Uri.parse(
                        'whatsapp://send?text=${Uri.encodeComponent(message)}');
                    if (await canLaunchUrl(fallbackUrl)) {
                      await launchUrl(fallbackUrl,
                          mode: LaunchMode.externalApplication);
                    } else {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('WhatsApp not available')),
                        );
                      }
                    }
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error opening WhatsApp: $e')),
                    );
                  }
                }
              },
              child: const Text('WhatsApp'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SOSProvider>(
      builder: (context, sosProvider, child) {
        return Theme(
          data: _isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme,
          child: Scaffold(
            appBar: CustomAppBar(
              title: 'Silent SOS',
              isDarkMode: _isDarkMode,
              onThemeToggle: _toggleTheme,
            ),
            body: Container(
              decoration: BoxDecoration(
                color: _isDarkMode ? AppTheme.darkGrey : AppTheme.white,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Status Section
                    StatusCard(
                      isMonitoring: sosProvider.isMonitoring,
                      statusText: sosProvider.status,
                      isConnected: sosProvider.isConnected,
                      isFaceDown: sosProvider.isFaceDown,
                    ),

                    const SizedBox(height: 20),

                    // Last SOS Event Preview
                    LastSOSPreview(
                      lastEvent: sosProvider.lastEvent,
                      onTap: () {
                        // Handle tap on last event
                      },
                    ),

                    const SizedBox(height: 30),

                    // Manual Test Button
                    SOSButton(
                      onPressed: () => _handleSOSPress(),
                      isLoading: false,
                      isEnabled: true,
                    ),

                    const SizedBox(height: 20),

                    // Monitoring Toggle
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.shield_outlined,
                              color: sosProvider.isMonitoring
                                  ? AppTheme.primaryRed
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.6),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Gesture Monitoring',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  Text(
                                    sosProvider.isMonitoring
                                        ? 'Active - Shake or flip to trigger SOS'
                                        : 'Inactive - Toggle to start monitoring',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withOpacity(0.7),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: sosProvider.isMonitoring,
                              onChanged: sosProvider.isLoading
                                  ? null
                                  : (_) => sosProvider.toggleMonitoring(),
                              activeThumbColor: AppTheme.primaryRed,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Status Information
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  size: 20,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Current Status',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              sosProvider.status,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: sosProvider.isLoading
                                        ? AppTheme.primaryRed
                                        : Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                  ),
                            ),
                            if (sosProvider.isLoading) ...[
                              const SizedBox(height: 8),
                              const LinearProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    AppTheme.primaryRed),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Instructions
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'How to Trigger SOS',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            const Text('• Shake phone 3 times rapidly'),
                            const Text('• Keep phone face down for 5 seconds'),
                            const Text('• Use the test button above'),
                            const Text('• Use the emergency FAB button'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: sosProvider.isLoading
                  ? null
                  : () => sosProvider.triggerManualSOS(reason: 'Manual FAB'),
              backgroundColor: AppTheme.primaryRed,
              foregroundColor: Colors.white,
              child: const Icon(Icons.emergency),
            ),
          ),
        );
      },
    );
  }
}
