import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../models/volunteer.dart';

/// Service for managing real-time volunteer map data from Firestore
/// Uses clean architecture with proper error handling
class VolunteerMapService {
  static final VolunteerMapService _instance = VolunteerMapService._internal();
  factory VolunteerMapService() => _instance;
  VolunteerMapService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get real-time stream of all active volunteers
  /// Automatically filters by isActive and calculates distance from user location
  Stream<List<Volunteer>> getVolunteersStream({
    double? userLatitude,
    double? userLongitude,
  }) {
    try {
      return _firestore
          .collection('volunteers')
          .where('isActive', isEqualTo: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) {
              try {
                final data = doc.data();
                final location = data['location'] as GeoPoint?;

                if (location == null) return null;

                // Calculate distance if user location provided
                double distance = 0.0;
                if (userLatitude != null && userLongitude != null) {
                  distance = Geolocator.distanceBetween(
                        userLatitude,
                        userLongitude,
                        location.latitude,
                        location.longitude,
                      ) /
                      1000; // Convert to km
                }

                return Volunteer(
                  id: doc.id,
                  name: data['name']?.toString() ?? '',
                  phoneNumber: data['phoneNumber']?.toString() ?? '',
                  email: data['email']?.toString() ?? '',
                  latitude: location.latitude,
                  longitude: location.longitude,
                  specialization: data['specialization']?.toString() ?? '',
                  isAvailable: data['isAvailable'] as bool? ?? false,
                  distance: distance,
                  lastSeen: (data['lastSeen'] as Timestamp?)?.toDate() ??
                      DateTime.now(),
                  profileImageUrl: data['profileImageUrl']?.toString() ?? '',
                );
              } catch (e) {
                print('Error parsing volunteer ${doc.id}: $e');
                return null;
              }
            })
            .whereType<Volunteer>()
            .toList();
      }).handleError((error) {
        print('Error in volunteers stream: $error');
        return <Volunteer>[];
      });
    } catch (e) {
      print('Failed to create volunteers stream: $e');
      return Stream.value(<Volunteer>[]);
    }
  }

  /// Get real-time stream of all active hospitals
  Stream<List<Hospital>> getHospitalsStream({
    double? userLatitude,
    double? userLongitude,
  }) {
    try {
      return _firestore
          .collection('hospitals')
          .where('isActive', isEqualTo: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) {
              try {
                final data = doc.data();
                final location = data['location'] as GeoPoint?;

                if (location == null) return null;

                // Calculate distance if user location provided
                double distance = 0.0;
                if (userLatitude != null && userLongitude != null) {
                  distance = Geolocator.distanceBetween(
                        userLatitude,
                        userLongitude,
                        location.latitude,
                        location.longitude,
                      ) /
                      1000; // Convert to km
                }

                return Hospital(
                  id: doc.id,
                  name: data['name']?.toString() ?? '',
                  address: data['address']?.toString() ?? '',
                  latitude: location.latitude,
                  longitude: location.longitude,
                  phoneNumber: data['phoneNumber']?.toString() ?? '',
                  emergencyNumber: data['emergencyNumber']?.toString() ?? '',
                  specialties: List<String>.from(data['specialties'] ?? []),
                  isEmergencyCenter:
                      data['isEmergencyCenter'] as bool? ?? false,
                  distance: distance,
                );
              } catch (e) {
                print('Error parsing hospital ${doc.id}: $e');
                return null;
              }
            })
            .whereType<Hospital>()
            .toList();
      }).handleError((error) {
        print('Error in hospitals stream: $error');
        return <Hospital>[];
      });
    } catch (e) {
      print('Failed to create hospitals stream: $e');
      return Stream.value(<Hospital>[]);
    }
  }

  /// Get real-time stream of all active ambulances
  Stream<List<Ambulance>> getAmbulancesStream({
    double? userLatitude,
    double? userLongitude,
  }) {
    try {
      return _firestore
          .collection('ambulances')
          .where('isActive', isEqualTo: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) {
              try {
                final data = doc.data();
                final location = data['location'] as GeoPoint?;

                if (location == null) return null;

                // Calculate distance if user location provided
                double distance = 0.0;
                if (userLatitude != null && userLongitude != null) {
                  distance = Geolocator.distanceBetween(
                        userLatitude,
                        userLongitude,
                        location.latitude,
                        location.longitude,
                      ) /
                      1000; // Convert to km
                }

                return Ambulance(
                  id: doc.id,
                  name: data['name']?.toString() ?? '',
                  phoneNumber: data['phoneNumber']?.toString() ?? '',
                  latitude: location.latitude,
                  longitude: location.longitude,
                  isAvailable: data['isAvailable'] as bool? ?? false,
                  driverName: data['driverName']?.toString() ?? '',
                  vehicleNumber: data['vehicleNumber']?.toString() ?? '',
                  equipment: List<String>.from(data['equipment'] ?? []),
                  distance: distance,
                );
              } catch (e) {
                print('Error parsing ambulance ${doc.id}: $e');
                return null;
              }
            })
            .whereType<Ambulance>()
            .toList();
      }).handleError((error) {
        print('Error in ambulances stream: $error');
        return <Ambulance>[];
      });
    } catch (e) {
      print('Failed to create ambulances stream: $e');
      return Stream.value(<Ambulance>[]);
    }
  }

  /// Get nearby volunteers within radius (in km)
  /// Uses client-side filtering for now (for production, use GeoFlutterFire)
  Future<List<Volunteer>> getNearbyVolunteers({
    required double latitude,
    required double longitude,
    required double radiusKm,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('volunteers')
          .where('isActive', isEqualTo: true)
          .where('isAvailable', isEqualTo: true)
          .get();

      final volunteers = <Volunteer>[];

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final location = data['location'] as GeoPoint?;

        if (location != null) {
          final distance = Geolocator.distanceBetween(
                latitude,
                longitude,
                location.latitude,
                location.longitude,
              ) /
              1000; // Convert to km

          if (distance <= radiusKm) {
            volunteers.add(Volunteer(
              id: doc.id,
              name: data['name']?.toString() ?? '',
              phoneNumber: data['phoneNumber']?.toString() ?? '',
              email: data['email']?.toString() ?? '',
              latitude: location.latitude,
              longitude: location.longitude,
              specialization: data['specialization']?.toString() ?? '',
              isAvailable: data['isAvailable'] as bool? ?? true,
              distance: distance,
              lastSeen:
                  (data['lastSeen'] as Timestamp?)?.toDate() ?? DateTime.now(),
              profileImageUrl: data['profileImageUrl']?.toString() ?? '',
            ));
          }
        }
      }

      // Sort by distance
      volunteers.sort((a, b) => a.distance.compareTo(b.distance));
      return volunteers;
    } catch (e) {
      print('Error getting nearby volunteers: $e');
      return [];
    }
  }
}
