import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../core/theme.dart';

/// OpenStreetMap Widget - 100% FREE, No API Key Required
///
/// This widget displays an interactive map using OpenStreetMap tiles.
/// Perfect for college projects and hackathons - completely free!
///
/// Features:
/// - No API key needed
/// - No billing required
/// - Works offline (with cached tiles)
/// - Real-time location tracking
/// - Custom markers support
class OpenStreetMapWidget extends StatefulWidget {
  /// Initial center position of the map
  final LatLng? initialCenter;

  /// Initial zoom level (1-18, higher = more zoomed in)
  final double initialZoom;

  /// Markers to display on the map
  final List<MapMarker> markers;

  /// Callback when map is tapped
  final Function(LatLng)? onMapTap;

  /// Whether to show user location button
  final bool showLocationButton;

  /// Whether to show zoom controls
  final bool showZoomControls;

  /// Callback when user location is available
  final Function(Position)? onLocationUpdate;

  const OpenStreetMapWidget({
    super.key,
    this.initialCenter,
    this.initialZoom = 13.0,
    this.markers = const [],
    this.onMapTap,
    this.showLocationButton = true,
    this.showZoomControls = true,
    this.onLocationUpdate,
  });

  @override
  State<OpenStreetMapWidget> createState() => _OpenStreetMapWidgetState();
}

class _OpenStreetMapWidgetState extends State<OpenStreetMapWidget> {
  // Map controller for programmatic control
  final MapController _mapController = MapController();

  // Current zoom level
  double _currentZoom = 13.0;

  // Current center position
  LatLng? _currentCenter;

  // User's current location
  Position? _userLocation;

  // Flag to prevent multiple simultaneous location requests
  bool _isGettingLocation = false;

  @override
  void initState() {
    super.initState();
    _currentZoom = widget.initialZoom;
    _currentCenter = widget.initialCenter;

    // Get user location if not provided - delay to let map render first
    // Note: This widget doesn't request permission, parent should handle it
    if (_currentCenter == null) {
      // Delay location request to prevent blocking UI
      // Only try if we have a reasonable default center
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted && !_isGettingLocation) {
          _getUserLocation();
        }
      });
    }
  }

  /// Get user's current location
  Future<void> _getUserLocation() async {
    if (!mounted || _isGettingLocation) return;

    _isGettingLocation = true;

    try {
      // Check if location services are enabled (with timeout)
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled()
          .timeout(const Duration(seconds: 3), onTimeout: () => false);
      if (!serviceEnabled) {
        print('Location services are disabled');
        _isGettingLocation = false;
        return;
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission()
          .timeout(const Duration(seconds: 2),
              onTimeout: () => LocationPermission.denied);

      if (permission == LocationPermission.denied) {
        print(
            'Location permissions are denied - parent should request permission');
        _isGettingLocation = false;
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        print('Location permissions are permanently denied');
        _isGettingLocation = false;
        return;
      }

      // Only proceed if permission is granted
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        print('Location permission not properly granted: $permission');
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
        // Use post-frame callback to ensure map is ready
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            try {
              setState(() {
                _userLocation = finalPosition;
                _currentCenter =
                    LatLng(finalPosition.latitude, finalPosition.longitude);
              });

              // Move map to user location (with delay to ensure controller is ready)
              Future.delayed(const Duration(milliseconds: 200), () {
                if (mounted && _currentCenter != null) {
                  try {
                    _mapController.move(_currentCenter!, _currentZoom);
                  } catch (e) {
                    print('Error moving map: $e');
                  }
                }
              });

              // Notify parent widget
              widget.onLocationUpdate?.call(finalPosition);
            } catch (e) {
              print('Error updating location state: $e');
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

  /// Move map to user's current location
  Future<void> _moveToUserLocation() async {
    if (!mounted) return;

    try {
      if (_userLocation != null) {
        final userLatLng =
            LatLng(_userLocation!.latitude, _userLocation!.longitude);
        // Delay to ensure controller is ready
        await Future.delayed(const Duration(milliseconds: 100));
        if (mounted) {
          _mapController.move(userLatLng, _currentZoom);
        }
      } else {
        await _getUserLocation();
        if (_userLocation != null && mounted) {
          final userLatLng =
              LatLng(_userLocation!.latitude, _userLocation!.longitude);
          await Future.delayed(const Duration(milliseconds: 100));
          if (mounted) {
            _mapController.move(userLatLng, _currentZoom);
          }
        }
      }
    } catch (e) {
      print('Error moving to user location: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Default center (San Francisco) if no location available
    final center = _currentCenter ?? const LatLng(37.7749, -122.4194);

    return Stack(
      children: [
        // OpenStreetMap - The free map solution!
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            // Initial center position
            initialCenter: center,
            // Initial zoom level
            initialZoom: _currentZoom,
            // Minimum zoom level (world view)
            minZoom: 3.0,
            // Maximum zoom level (street level)
            maxZoom: 18.0,
            // Callback when map is tapped
            onTap: (tapPosition, point) {
              widget.onMapTap?.call(point);
            },
            // Update zoom and center when map moves
            onMapEvent: (mapEvent) {
              // Update current zoom and center from map controller
              // This is called whenever the map moves or zooms
              if (mounted) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    try {
                      setState(() {
                        _currentZoom = _mapController.camera.zoom;
                        _currentCenter = _mapController.camera.center;
                      });
                    } catch (e) {
                      // Camera might not be initialized yet, ignore
                      print('Camera not ready: $e');
                    }
                  }
                });
              }
            },
          ),
          children: [
            // Tile Layer - OpenStreetMap tiles (FREE!)
            TileLayer(
              // OpenStreetMap tile server URL
              // This is completely free and requires no API key!
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              // User agent (required by OpenStreetMap)
              userAgentPackageName: 'com.example.dev',
              // Maximum zoom level for tiles
              maxZoom: 19,
              // Additional options for better performance
              tileProvider: NetworkTileProvider(),
            ),

            // Marker Layer - Display markers on the map
            if (widget.markers.isNotEmpty)
              MarkerLayer(
                markers: widget.markers.map((marker) {
                  return Marker(
                    point: marker.position,
                    width: marker.width,
                    height: marker.height,
                    child: marker.child,
                  );
                }).toList(),
              ),

            // User Location Marker - Show user's current position
            if (_userLocation != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(
                        _userLocation!.latitude, _userLocation!.longitude),
                    width: 40,
                    height: 40,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primaryBlue,
                          width: 3,
                        ),
                      ),
                      child: const Icon(
                        Icons.my_location,
                        color: AppColors.primaryBlue,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),

        // Zoom Controls - Zoom in/out buttons
        if (widget.showZoomControls)
          Positioned(
            right: 16,
            bottom: 100,
            child: Column(
              children: [
                // Zoom In Button
                FloatingActionButton(
                  mini: true,
                  heroTag: 'zoom_in',
                  onPressed: () {
                    try {
                      if (mounted) {
                        final newZoom = (_currentZoom + 1).clamp(3.0, 18.0);
                        _mapController.move(_currentCenter ?? center, newZoom);
                        setState(() {
                          _currentZoom = newZoom;
                        });
                      }
                    } catch (e) {
                      print('Error zooming in: $e');
                    }
                  },
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                // Zoom Out Button
                FloatingActionButton(
                  mini: true,
                  heroTag: 'zoom_out',
                  onPressed: () {
                    try {
                      if (mounted) {
                        final newZoom = (_currentZoom - 1).clamp(3.0, 18.0);
                        _mapController.move(_currentCenter ?? center, newZoom);
                        setState(() {
                          _currentZoom = newZoom;
                        });
                      }
                    } catch (e) {
                      print('Error zooming out: $e');
                    }
                  },
                  child: const Icon(Icons.remove),
                ),
              ],
            ),
          ),

        // Location Button - Center map on user location
        if (widget.showLocationButton)
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton(
              mini: true,
              heroTag: 'location',
              onPressed: _moveToUserLocation,
              backgroundColor: AppColors.primaryBlue,
              child: const Icon(
                Icons.my_location,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }
}

/// Marker data class for map markers
class MapMarker {
  /// Position of the marker
  final LatLng position;

  /// Width of the marker
  final double width;

  /// Height of the marker
  final double height;

  /// Widget to display as marker
  final Widget child;

  const MapMarker({
    required this.position,
    this.width = 40,
    this.height = 40,
    required this.child,
  });
}
