import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../models/volunteer.dart';
import '../services/volunteer_map_service.dart';
import '../services/location_service.dart';

/// Provider for managing volunteer map state
/// Uses clean architecture with proper state management
class VolunteerMapProvider extends ChangeNotifier {
  final VolunteerMapService _mapService = VolunteerMapService();
  final LocationService _locationService = LocationService();

  // State
  Position? _userPosition;
  List<Volunteer> _volunteers = [];
  List<Hospital> _hospitals = [];
  List<Ambulance> _ambulances = [];
  bool _isLoading = true;
  String? _error;

  // Filters
  bool _showVolunteers = true;
  bool _showHospitals = true;
  bool _showAmbulances = true;

  // Location tracking
  StreamSubscription<Position>? _positionStream;

  // Firestore stream subscriptions
  StreamSubscription<List<Volunteer>>? _volunteersSubscription;
  StreamSubscription<List<Hospital>>? _hospitalsSubscription;
  StreamSubscription<List<Ambulance>>? _ambulancesSubscription;

  // Initialization flag
  bool _isInitialized = false;

  // Getters
  Position? get userPosition => _userPosition;
  List<Volunteer> get volunteers => _volunteers;
  List<Hospital> get hospitals => _hospitals;
  List<Ambulance> get ambulances => _ambulances;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get showVolunteers => _showVolunteers;
  bool get showHospitals => _showHospitals;
  bool get showAmbulances => _showAmbulances;

  /// Initialize the map provider - Fast initialization, loads data in background
  Future<void> initialize() async {
    if (_isInitialized) {
      // Already initialized, just refresh data
      _loadMapData();
      return;
    }

    // Set loading briefly, then show map immediately
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Mark as initialized quickly so map shows immediately
    _isInitialized = true;
    _isLoading = false;
    notifyListeners();

    // Load everything in background (non-blocking)
    _initializeBackground();
  }

  /// Initialize location and data in background
  Future<void> _initializeBackground() async {
    try {
      // Start Firestore streams immediately (fastest)
      _loadMapData();

      // Get location in background (non-blocking)
      _getCurrentLocation().then((_) {
        // Once location is available, start tracking
        _startLocationTracking();
      }).catchError((e) {
        print('Warning: Could not get initial location: $e');
      });
    } catch (e) {
      print('Error in background initialization: $e');
      _error = 'Some features may not be available';
      notifyListeners();
    }
  }

  /// Get current location - Fast with shorter timeout
  Future<void> _getCurrentLocation() async {
    try {
      // Quick permission check
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        // Don't request here - let UI handle it
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        return;
      }

      // Check if location services are enabled (quick check)
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled()
          .timeout(const Duration(seconds: 2));
      if (!serviceEnabled) {
        return;
      }

      // Get location with shorter timeout for faster response
      final position = await _locationService.getCurrentLocation().timeout(
        const Duration(seconds: 5), // Reduced from 10 to 5 seconds
        onTimeout: () {
          print('Location request timed out');
          return null;
        },
      );

      if (position != null) {
        _userPosition = position;
        notifyListeners();
      }
    } catch (e) {
      print('Error getting location: $e');
      // Don't throw - allow app to continue without location
    }
  }

  /// Start tracking user location in real-time
  void _startLocationTracking() {
    try {
      _positionStream?.cancel();

      _positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 50, // Update every 50 meters
        ),
      ).listen(
        (position) {
          try {
            _userPosition = position;
            // Reload map data with new location to recalculate distances
            // Don't await - let it run in background
            _loadMapData().catchError((e) {
              print('Error reloading map data: $e');
            });
            notifyListeners();
          } catch (e) {
            print('Error in location stream callback: $e');
          }
        },
        onError: (error) {
          print('Location stream error: $error');
          // Don't crash - just log the error
        },
        cancelOnError: false, // Keep stream alive even on errors
      );
    } catch (e) {
      print('Error starting location tracking: $e');
      // Don't throw - allow app to continue without location tracking
    }
  }

  /// Load map data from Firestore streams - Fast, non-blocking
  Future<void> _loadMapData() async {
    try {
      // Cancel existing subscriptions safely (don't await - do in parallel)
      Future.wait([
        _volunteersSubscription?.cancel().catchError((e) {
              print('Error canceling volunteers subscription: $e');
            }) ??
            Future.value(),
        _hospitalsSubscription?.cancel().catchError((e) {
              print('Error canceling hospitals subscription: $e');
            }) ??
            Future.value(),
        _ambulancesSubscription?.cancel().catchError((e) {
              print('Error canceling ambulances subscription: $e');
            }) ??
            Future.value(),
      ]);

      // Listen to volunteers stream with error handling
      try {
        _volunteersSubscription = _mapService
            .getVolunteersStream(
          userLatitude: _userPosition?.latitude,
          userLongitude: _userPosition?.longitude,
        )
            .listen(
          (volunteers) {
            try {
              _volunteers = volunteers;
              notifyListeners();
            } catch (e) {
              print('Error updating volunteers: $e');
            }
          },
          onError: (error) {
            print('Error in volunteers stream: $error');
            // Set empty list on error to prevent crashes
            _volunteers = [];
            notifyListeners();
          },
          cancelOnError: false, // Keep stream alive
        );
      } catch (e) {
        print('Error subscribing to volunteers stream: $e');
        _volunteers = [];
      }

      // Listen to hospitals stream with error handling
      try {
        _hospitalsSubscription = _mapService
            .getHospitalsStream(
          userLatitude: _userPosition?.latitude,
          userLongitude: _userPosition?.longitude,
        )
            .listen(
          (hospitals) {
            try {
              _hospitals = hospitals;
              notifyListeners();
            } catch (e) {
              print('Error updating hospitals: $e');
            }
          },
          onError: (error) {
            print('Error in hospitals stream: $error');
            _hospitals = [];
            notifyListeners();
          },
          cancelOnError: false,
        );
      } catch (e) {
        print('Error subscribing to hospitals stream: $e');
        _hospitals = [];
      }

      // Listen to ambulances stream with error handling
      try {
        _ambulancesSubscription = _mapService
            .getAmbulancesStream(
          userLatitude: _userPosition?.latitude,
          userLongitude: _userPosition?.longitude,
        )
            .listen(
          (ambulances) {
            try {
              _ambulances = ambulances;
              notifyListeners();
            } catch (e) {
              print('Error updating ambulances: $e');
            }
          },
          onError: (error) {
            print('Error in ambulances stream: $error');
            _ambulances = [];
            notifyListeners();
          },
          cancelOnError: false,
        );
      } catch (e) {
        print('Error subscribing to ambulances stream: $e');
        _ambulances = [];
      }
    } catch (e, stackTrace) {
      print('Error loading map data: $e');
      print('Stack trace: $stackTrace');
      _error = 'Failed to load map data. Please check your connection.';
      // Set empty lists to prevent null errors
      _volunteers = [];
      _hospitals = [];
      _ambulances = [];
      notifyListeners();
    }
  }

  /// Toggle volunteer visibility
  void toggleVolunteers() {
    _showVolunteers = !_showVolunteers;
    notifyListeners();
  }

  /// Toggle hospital visibility
  void toggleHospitals() {
    _showHospitals = !_showHospitals;
    notifyListeners();
  }

  /// Toggle ambulance visibility
  void toggleAmbulances() {
    _showAmbulances = !_showAmbulances;
    notifyListeners();
  }

  /// Refresh map data
  Future<void> refresh() async {
    _isInitialized = false; // Reset flag to allow re-initialization
    await initialize();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _volunteersSubscription?.cancel();
    _hospitalsSubscription?.cancel();
    _ambulancesSubscription?.cancel();
    super.dispose();
  }
}
