import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:latlong2/latlong.dart';
import '../../core/theme.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/openstreetmap_widget.dart';
import '../../models/volunteer.dart';
import '../../providers/volunteer_map_provider.dart';
import 'chat_screen.dart';

/// Volunteer Map Screen using OpenStreetMap - 100% FREE, No API Key!
///
/// This screen displays volunteers, hospitals, and ambulances on an OpenStreetMap.
/// Completely free solution perfect for college projects and hackathons.
class VolunteerMapOSMScreen extends StatefulWidget {
  const VolunteerMapOSMScreen({super.key});

  @override
  State<VolunteerMapOSMScreen> createState() => _VolunteerMapOSMScreenState();
}

class _VolunteerMapOSMScreenState extends State<VolunteerMapOSMScreen> {
  bool _isDarkMode = false;
  bool _locationPermissionGranted = false;
  Position? _userPosition;
  final double _initialZoom = 13.0;
  bool _isGettingLocation =
      false; // Flag to prevent multiple simultaneous location requests

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  /// Initialize map and request permissions
  Future<void> _initializeMap() async {
    // Delay initialization to let UI render first
    await Future.delayed(const Duration(milliseconds: 100));

    if (!mounted) return;

    // Initialize provider immediately (non-blocking)
    try {
      context.read<VolunteerMapProvider>().initialize();
    } catch (e) {
      print('Error initializing provider: $e');
    }

    // Request location permission in background (with delay)
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _requestLocationPermission();
      }
    });
  }

  /// Request location permission
  Future<void> _requestLocationPermission() async {
    try {
      // Check current status first
      var status = await Permission.location.status;

      // If already granted, get location immediately
      if (status == PermissionStatus.granted) {
        if (mounted) {
          setState(() {
            _locationPermissionGranted = true;
          });
        }
        // Small delay before getting location
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            _getUserLocation();
          }
        });
        return;
      }

      // Request permission if not granted
      status = await Permission.location.request();
      if (mounted) {
        setState(() {
          _locationPermissionGranted = status == PermissionStatus.granted;
        });
      }

      // Get user location if permission granted
      if (_locationPermissionGranted) {
        // Small delay to ensure permission is fully processed
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            _getUserLocation();
          }
        });
      }
    } catch (e) {
      print('Error requesting location permission: $e');
    }
  }

  /// Get user's current location
  Future<void> _getUserLocation() async {
    if (!mounted || _isGettingLocation) return;

    _isGettingLocation = true;

    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled()
          .timeout(const Duration(seconds: 3), onTimeout: () => false);
      if (!serviceEnabled) {
        print('Location services are disabled');
        _isGettingLocation = false;
        return;
      }

      // Try to get last known position first (faster, no GPS needed)
      Position? position;
      try {
        position = await Geolocator.getLastKnownPosition()
            .timeout(const Duration(seconds: 1));

        if (position != null) {
          print('Using last known position');
        }
      } catch (e) {
        print('No last known position: $e');
      }

      // If no last known position, get current position
      if (position == null) {
        try {
          print('Getting current position...');
          position = await Geolocator.getCurrentPosition(
            desiredAccuracy:
                LocationAccuracy.low, // Use low for faster response
            timeLimit: const Duration(seconds: 10), // Increased timeout
          );
        } catch (e) {
          print('Error getting current position: $e');
          _isGettingLocation = false;
          return;
        }
      }

      // Position is guaranteed to be non-null here (either from lastKnown or getCurrentPosition)
      if (mounted && position != null) {
        final finalPosition =
            position; // Safe: position is non-null at this point
        // Use post-frame callback to prevent rapid setState calls
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            try {
              setState(() {
                _userPosition = finalPosition;
              });
            } catch (e) {
              print('Error updating location: $e');
            }
          }
        });
      }
    } catch (e) {
      print('Error getting user location: $e');
      // Don't crash - just log the error
    } finally {
      _isGettingLocation = false;
    }
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  /// Build markers for volunteers, hospitals, and ambulances
  ///
  /// This method creates custom markers for each type of emergency responder:
  /// - Volunteers: Green (available) or Red (busy) with person icon
  /// - Hospitals: Red with hospital icon
  /// - Ambulances: Orange (available) or Red (busy) with ambulance icon
  ///
  /// All markers are tappable and show bottom sheets with details.
  /// Markers update in real-time as Firestore data changes.
  List<MapMarker> _buildMarkers(VolunteerMapProvider provider) {
    final List<MapMarker> markers = [];

    // ============================================
    // VOLUNTEER MARKERS
    // ============================================
    // Green = Available, Red = Busy
    if (provider.showVolunteers) {
      for (final volunteer in provider.volunteers) {
        markers.add(
          MapMarker(
            position: LatLng(volunteer.latitude, volunteer.longitude),
            width: 56,
            height: 56,
            child: GestureDetector(
              onTap: () => _showVolunteerBottomSheet(volunteer),
              child: Container(
                decoration: BoxDecoration(
                  // Color based on availability
                  color: volunteer.isAvailable
                      ? AppColors.successGreen
                      : AppColors.primaryRed,
                  shape: BoxShape.circle,
                  // White border for visibility
                  border: Border.all(color: Colors.white, width: 3),
                  // Shadow for depth
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                      spreadRadius: 1,
                    ),
                  ],
                ),
                // Person icon for volunteers
                child: Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ),
        );
      }
    }

    // ============================================
    // HOSPITAL MARKERS
    // ============================================
    // Always red (emergency color)
    if (provider.showHospitals) {
      for (final hospital in provider.hospitals) {
        markers.add(
          MapMarker(
            position: LatLng(hospital.latitude, hospital.longitude),
            width: 56,
            height: 56,
            child: GestureDetector(
              onTap: () => _showHospitalBottomSheet(hospital),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.primaryRed,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                      spreadRadius: 1,
                    ),
                  ],
                ),
                // Hospital icon
                child: const Icon(
                  Icons.local_hospital,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ),
        );
      }
    }

    // ============================================
    // AMBULANCE MARKERS
    // ============================================
    // Orange = Available, Red = Busy
    if (provider.showAmbulances) {
      for (final ambulance in provider.ambulances) {
        markers.add(
          MapMarker(
            position: LatLng(ambulance.latitude, ambulance.longitude),
            width: 56,
            height: 56,
            child: GestureDetector(
              onTap: () => _showAmbulanceBottomSheet(ambulance),
              child: Container(
                decoration: BoxDecoration(
                  // Color based on availability
                  color: ambulance.isAvailable
                      ? Colors.orange
                      : AppColors.primaryRed,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                      spreadRadius: 1,
                    ),
                  ],
                ),
                // Ambulance icon
                child: const Icon(
                  Icons.airport_shuttle,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ),
        );
      }
    }

    return markers;
  }

  /// Show volunteer details bottom sheet
  ///
  /// Displays a modern, rounded bottom sheet with:
  /// - Volunteer name, specialization, and availability status
  /// - Distance from user
  /// - Phone number
  /// - Last seen timestamp
  /// - Two action buttons: Call and Chat
  void _showVolunteerBottomSheet(Volunteer volunteer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      // Smooth animation with rounded corners
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: _isDarkMode ? AppColors.darkGrey : AppColors.white,
          // Modern rounded corners (top corners only)
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          // Subtle shadow for depth
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Volunteer Details',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _isDarkMode
                          ? AppColors.lightGrey
                          : AppColors.textDark,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: volunteer.isAvailable
                              ? AppColors.successGreen
                              : AppColors.primaryRed,
                          child: Text(
                            volunteer.name[0].toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                volunteer.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                volunteer.specialization,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: volunteer.isAvailable
                                      ? AppColors.successGreen
                                      : AppColors.primaryRed,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  volunteer.isAvailable ? 'Available' : 'Busy',
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildInfoRow(
                      Icons.location_on,
                      'Distance',
                      '${volunteer.distance.toStringAsFixed(1)} km away',
                    ),
                    _buildInfoRow(
                      Icons.phone,
                      'Phone',
                      volunteer.phoneNumber,
                    ),
                    _buildInfoRow(
                      Icons.email,
                      'Email',
                      volunteer.email,
                    ),
                    _buildInfoRow(
                      Icons.access_time,
                      'Last Seen',
                      _formatLastSeen(volunteer.lastSeen),
                    ),
                    const SizedBox(height: 24),
                    // Action buttons: Call and Chat
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _callVolunteer(volunteer),
                            icon: const Icon(Icons.phone, size: 20),
                            label: const Text('Call'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.successGreen,
                              foregroundColor: AppColors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _openChat(volunteer),
                            icon: const Icon(Icons.chat, size: 20),
                            label: const Text('Chat'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryBlue,
                              foregroundColor: AppColors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Show hospital details bottom sheet
  void _showHospitalBottomSheet(Hospital hospital) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.5,
        decoration: BoxDecoration(
          color: _isDarkMode ? AppColors.darkGrey : AppColors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Hospital Details',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _isDarkMode
                          ? AppColors.lightGrey
                          : AppColors.textDark,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hospital.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      hospital.address,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      Icons.location_on,
                      'Distance',
                      '${hospital.distance.toStringAsFixed(1)} km away',
                    ),
                    _buildInfoRow(
                      Icons.phone,
                      'Phone',
                      hospital.phoneNumber,
                    ),
                    _buildInfoRow(
                      Icons.emergency,
                      'Emergency',
                      hospital.emergencyNumber,
                    ),
                    _buildInfoRow(
                      Icons.medical_services,
                      'Specialties',
                      hospital.specialties.join(', '),
                    ),
                    const SizedBox(height: 24),
                    // Emergency call button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _callHospital(hospital),
                        icon: const Icon(Icons.phone, size: 22),
                        label: const Text('Call Emergency'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryRed,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Show ambulance details bottom sheet
  ///
  /// Displays ambulance information with:
  /// - Ambulance name and vehicle number
  /// - Distance from user
  /// - Driver name
  /// - Phone number
  /// - Equipment list
  /// - Call button
  void _showAmbulanceBottomSheet(Ambulance ambulance) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.55,
        decoration: BoxDecoration(
          color: _isDarkMode ? AppColors.darkGrey : AppColors.white,
          // Modern rounded corners
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Ambulance Details',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _isDarkMode
                          ? AppColors.lightGrey
                          : AppColors.textDark,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ambulance.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Vehicle: ${ambulance.vehicleNumber}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      Icons.location_on,
                      'Distance',
                      '${ambulance.distance.toStringAsFixed(1)} km away',
                    ),
                    _buildInfoRow(
                      Icons.person,
                      'Driver',
                      ambulance.driverName,
                    ),
                    _buildInfoRow(
                      Icons.phone,
                      'Phone',
                      ambulance.phoneNumber,
                    ),
                    _buildInfoRow(
                      Icons.medical_services,
                      'Equipment',
                      ambulance.equipment.join(', '),
                    ),
                    const SizedBox(height: 24),
                    // Ambulance call button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _callAmbulance(ambulance),
                        icon: const Icon(Icons.phone, size: 22),
                        label: const Text('Call Ambulance'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryRed,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primaryBlue),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatLastSeen(DateTime lastSeen) {
    final now = DateTime.now();
    final difference = now.difference(lastSeen);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  Future<void> _callVolunteer(Volunteer volunteer) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: volunteer.phoneNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        _showErrorSnackBar('Could not make phone call');
      }
    } catch (e) {
      _showErrorSnackBar('Error making phone call: $e');
    }
  }

  Future<void> _openChat(Volunteer volunteer) async {
    Navigator.pop(context); // Close bottom sheet first
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(volunteer: volunteer),
      ),
    );
  }

  Future<void> _callHospital(Hospital hospital) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: hospital.emergencyNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        _showErrorSnackBar('Could not make phone call');
      }
    } catch (e) {
      _showErrorSnackBar('Error making phone call: $e');
    }
  }

  Future<void> _callAmbulance(Ambulance ambulance) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: ambulance.phoneNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        _showErrorSnackBar('Could not make phone call');
      }
    } catch (e) {
      _showErrorSnackBar('Error making phone call: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.primaryRed,
      ),
    );
  }

  /// Build method - Main UI for the volunteer map screen
  ///
  /// Architecture:
  /// - Uses Consumer<VolunteerMapProvider> for real-time updates
  /// - OpenStreetMapWidget displays the map with markers
  /// - Markers update automatically when Firestore data changes
  /// - Filter controls allow toggling marker visibility
  /// - Loading and error states are handled gracefully
  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _isDarkMode ? AppThemeV2.dark() : AppThemeV2.light(),
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'Volunteer Map (OpenStreetMap)',
          isDarkMode: _isDarkMode,
          onThemeToggle: _toggleTheme,
        ),
        // ============================================
        // REAL-TIME DATA STREAM
        // ============================================
        // Consumer automatically rebuilds when provider data changes
        // This ensures markers update in real-time as Firestore data changes
        body: Consumer<VolunteerMapProvider>(
          builder: (context, provider, child) {
            // Wrap in error boundary to prevent crashes
            try {
              // ============================================
              // DETERMINE MAP CENTER
              // ============================================
              // Priority: User position > Provider position > Default (San Francisco)
              LatLng initialCenter;
              try {
                initialCenter = _userPosition != null
                    ? LatLng(_userPosition!.latitude, _userPosition!.longitude)
                    : provider.userPosition != null
                        ? LatLng(
                            provider.userPosition!.latitude,
                            provider.userPosition!.longitude,
                          )
                        : const LatLng(
                            37.7749, -122.4194); // Default: San Francisco
              } catch (e) {
                print('Error getting initial center: $e');
                initialCenter = const LatLng(37.7749, -122.4194);
              }

              // ============================================
              // BUILD MARKERS FROM FIRESTORE DATA
              // ============================================
              // Markers are built from provider's real-time Firestore streams
              // Automatically updates when volunteers/hospitals/ambulances change
              List<MapMarker> markers;
              try {
                markers = _buildMarkers(provider);
              } catch (e) {
                print('Error building markers: $e');
                markers = [];
              }

              return Stack(
                children: [
                  // ============================================
                  // OPENSTREETMAP WIDGET - 100% FREE!
                  // ============================================
                  // Displays the map with:
                  // - OpenStreetMap tiles (no API key needed)
                  // - User location marker (blue)
                  // - Emergency responder markers (volunteers, hospitals, ambulances)
                  // - Zoom controls and location button
                  OpenStreetMapWidget(
                    initialCenter: initialCenter,
                    initialZoom: _initialZoom,
                    markers: markers, // Real-time markers from Firestore
                    showLocationButton: true, // Floating button to re-center
                    showZoomControls: true, // Zoom in/out buttons
                    onLocationUpdate: (position) {
                      // Update user position when location changes
                      // Debounced to prevent rapid setState calls
                      if (mounted) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) {
                            try {
                              setState(() {
                                _userPosition = position;
                              });
                            } catch (e) {
                              print('Error updating location: $e');
                            }
                          }
                        });
                      }
                    },
                  ),

                  // ============================================
                  // FILTER CONTROLS
                  // ============================================
                  // Floating buttons to toggle marker visibility
                  // - Volunteers (green/red)
                  // - Hospitals (red)
                  // - Ambulances (orange/red)
                  Positioned(
                    top: 16,
                    right: 16,
                    child: Column(
                      children: [
                        _buildFilterButton(
                          icon: Icons.people,
                          isActive: provider.showVolunteers,
                          onTap: () => provider.toggleVolunteers(),
                        ),
                        const SizedBox(height: 8),
                        _buildFilterButton(
                          icon: Icons.local_hospital,
                          isActive: provider.showHospitals,
                          onTap: () => provider.toggleHospitals(),
                        ),
                        const SizedBox(height: 8),
                        _buildFilterButton(
                          icon: Icons.airport_shuttle,
                          isActive: provider.showAmbulances,
                          onTap: () => provider.toggleAmbulances(),
                        ),
                      ],
                    ),
                  ),

                  // ============================================
                  // LOADING INDICATOR
                  // ============================================
                  // Shows while fetching initial Firestore data
                  // Non-blocking - map displays immediately
                  if (provider.isLoading)
                    if (provider.isLoading)
                      Positioned(
                        top: 16,
                        left: 16,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Loading data...',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _isDarkMode
                                      ? AppColors.lightGrey
                                      : AppColors.textDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                  // Error message if any
                  if (provider.error != null)
                    Positioned(
                      bottom: 100,
                      left: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade300),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline,
                                color: Colors.red.shade700),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                provider.error!,
                                style: TextStyle(
                                  color: Colors.red.shade900,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () {
                                // Error will clear when provider updates
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Permission denied message
                  if (!_locationPermissionGranted)
                    Positioned(
                      bottom: 16,
                      left: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.shade300),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.location_off,
                                color: Colors.orange.shade700),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Location permission needed for your location',
                                style: TextStyle(
                                  color: Colors.orange.shade900,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: _requestLocationPermission,
                              child: const Text('Grant'),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            } catch (e, stackTrace) {
              print('Error in VolunteerMapOSMScreen builder: $e');
              print('Stack trace: $stackTrace');
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 80,
                        color: AppColors.primaryRed,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Error Loading Map',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: _isDarkMode
                              ? AppColors.lightGrey
                              : AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'An unexpected error occurred. Please try again.',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.primaryRed,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          if (mounted) {
                            context.read<VolunteerMapProvider>().refresh();
                          }
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }

  /// Build filter button for toggling marker visibility
  ///
  /// Creates a circular floating button that:
  /// - Changes color when active (blue) vs inactive (white)
  /// - Has shadow for depth
  /// - Toggles marker visibility when tapped
  Widget _buildFilterButton({
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          // Active = blue, Inactive = white
          color: isActive ? AppColors.primaryBlue : AppColors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: isActive ? AppColors.white : AppColors.textDark,
        ),
      ),
    );
  }
}
