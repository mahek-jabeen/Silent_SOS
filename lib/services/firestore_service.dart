import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';
import '../models/contact.dart';
import '../models/volunteer.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // ========== CONTACTS ==========

  // Get user's contacts
  Stream<List<Contact>> getContacts() {
    if (currentUserId == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('contacts')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Contact(
          id: doc.id,
          name: data['name'] ?? '',
          phoneNumber: data['phoneNumber'] ?? '',
          type: ContactType.values.firstWhere(
            (e) => e.toString().split('.').last == data['type'],
            orElse: () => ContactType.call,
          ),
          isEnabled: data['isEnabled'] ?? true,
          isPrimary: data['isPrimary'] ?? false,
          relation: data['relation'] ?? 'Contact',
        );
      }).toList();
    });
  }

  // Add contact
  Future<void> addContact(Contact contact) async {
    if (currentUserId == null) throw 'User not authenticated';

    await _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('contacts')
        .doc(contact.id)
        .set({
      'name': contact.name,
      'phoneNumber': contact.phoneNumber,
      'type': contact.type.toString().split('.').last,
      'isEnabled': contact.isEnabled,
      'isPrimary': contact.isPrimary,
      'relation': contact.relation,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Update contact
  Future<void> updateContact(Contact contact) async {
    if (currentUserId == null) throw 'User not authenticated';

    await _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('contacts')
        .doc(contact.id)
        .update({
      'name': contact.name,
      'phoneNumber': contact.phoneNumber,
      'type': contact.type.toString().split('.').last,
      'isEnabled': contact.isEnabled,
      'isPrimary': contact.isPrimary,
      'relation': contact.relation,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Delete contact
  Future<void> deleteContact(String contactId) async {
    if (currentUserId == null) throw 'User not authenticated';

    await _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('contacts')
        .doc(contactId)
        .delete();
  }

  // Set primary contact
  Future<void> setPrimaryContact(String contactId) async {
    if (currentUserId == null) throw 'User not authenticated';

    // Remove primary from all contacts
    final contactsSnapshot = await _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('contacts')
        .get();

    final batch = _firestore.batch();

    for (final doc in contactsSnapshot.docs) {
      batch.update(doc.reference, {
        'isPrimary': doc.id == contactId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  // ========== VOLUNTEERS ==========

  // Get all volunteers
  Stream<List<Volunteer>> getVolunteers() {
    return _firestore
        .collection('volunteers')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Volunteer(
          id: doc.id,
          name: data['name'] ?? '',
          phoneNumber: data['phoneNumber'] ?? '',
          email: data['email'] ?? '',
          latitude: (data['location'] as GeoPoint?)?.latitude ?? 0.0,
          longitude: (data['location'] as GeoPoint?)?.longitude ?? 0.0,
          specialization: data['specialization'] ?? '',
          isAvailable: data['isAvailable'] ?? false,
          distance: 0.0, // Will be calculated on client side
          lastSeen:
              (data['lastSeen'] as Timestamp?)?.toDate() ?? DateTime.now(),
          profileImageUrl: data['profileImageUrl'] ?? '',
        );
      }).toList();
    });
  }

  // Get volunteers near location
  Future<List<Volunteer>> getVolunteersNearLocation({
    required double latitude,
    required double longitude,
    required double radiusKm,
  }) async {
    // Note: This is a simplified version. For production, use GeoFlutterFire
    // or implement proper geospatial queries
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
        final distance = _calculateDistance(
          latitude,
          longitude,
          location.latitude,
          location.longitude,
        );

        if (distance <= radiusKm) {
          volunteers.add(Volunteer(
            id: doc.id,
            name: data['name'] ?? '',
            phoneNumber: data['phoneNumber'] ?? '',
            email: data['email'] ?? '',
            latitude: location.latitude,
            longitude: location.longitude,
            specialization: data['specialization'] ?? '',
            isAvailable: data['isAvailable'] ?? false,
            distance: distance,
            lastSeen:
                (data['lastSeen'] as Timestamp?)?.toDate() ?? DateTime.now(),
            profileImageUrl: data['profileImageUrl'] ?? '',
          ));
        }
      }
    }

    // Sort by distance
    volunteers.sort((a, b) => a.distance.compareTo(b.distance));
    return volunteers;
  }

  // Update volunteer location
  Future<void> updateVolunteerLocation({
    required String volunteerId,
    required double latitude,
    required double longitude,
  }) async {
    await _firestore.collection('volunteers').doc(volunteerId).update({
      'location': GeoPoint(latitude, longitude),
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  // ========== HOSPITALS ==========

  // Get all hospitals
  Stream<List<Hospital>> getHospitals() {
    return _firestore
        .collection('hospitals')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Hospital(
          id: doc.id,
          name: data['name'] ?? '',
          address: data['address'] ?? '',
          latitude: (data['location'] as GeoPoint?)?.latitude ?? 0.0,
          longitude: (data['location'] as GeoPoint?)?.longitude ?? 0.0,
          phoneNumber: data['phoneNumber'] ?? '',
          emergencyNumber: data['emergencyNumber'] ?? '',
          specialties: List<String>.from(data['specialties'] ?? []),
          isEmergencyCenter: data['isEmergencyCenter'] ?? false,
          distance: 0.0, // Will be calculated on client side
        );
      }).toList();
    });
  }

  // ========== AMBULANCES ==========

  // Get all ambulances
  Stream<List<Ambulance>> getAmbulances() {
    return _firestore
        .collection('ambulances')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Ambulance(
          id: doc.id,
          name: data['name'] ?? '',
          phoneNumber: data['phoneNumber'] ?? '',
          latitude: (data['location'] as GeoPoint?)?.latitude ?? 0.0,
          longitude: (data['location'] as GeoPoint?)?.longitude ?? 0.0,
          isAvailable: data['isAvailable'] ?? false,
          driverName: data['driverName'] ?? '',
          vehicleNumber: data['vehicleNumber'] ?? '',
          equipment: List<String>.from(data['equipment'] ?? []),
          distance: 0.0, // Will be calculated on client side
        );
      }).toList();
    });
  }

  // ========== SOS EVENTS ==========

  // Create SOS event
  Future<String> createSOSEvent({
    required String eventType,
    required double latitude,
    required double longitude,
    String? message,
  }) async {
    if (currentUserId == null) throw 'User not authenticated';

    final docRef = await _firestore.collection('sosEvents').add({
      'userId': currentUserId,
      'eventType': eventType,
      'location': GeoPoint(latitude, longitude),
      'message': message,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }

  // Get user's SOS events
  Stream<List<Map<String, dynamic>>> getUserSOSEvents() {
    if (currentUserId == null) return Stream.value([]);

    return _firestore
        .collection('sosEvents')
        .where('userId', isEqualTo: currentUserId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          ...data,
          'createdAt': (data['createdAt'] as Timestamp?)?.toDate(),
          'updatedAt': (data['updatedAt'] as Timestamp?)?.toDate(),
        };
      }).toList();
    });
  }

  // ========== USER PROFILE ==========

  // Get user profile
  Future<Map<String, dynamic>?> getUserProfile() async {
    if (currentUserId == null) return null;

    final doc = await _firestore.collection('users').doc(currentUserId).get();

    if (doc.exists) {
      final data = doc.data()!;
      return {
        'uid': doc.id,
        ...data,
        'createdAt': (data['createdAt'] as Timestamp?)?.toDate(),
        'lastLoginAt': (data['lastLoginAt'] as Timestamp?)?.toDate(),
      };
    }
    return null;
  }

  // Update user profile
  Future<void> updateUserProfile(Map<String, dynamic> data) async {
    if (currentUserId == null) throw 'User not authenticated';

    await _firestore.collection('users').doc(currentUserId).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ========== HELPER METHODS ==========

  // Calculate distance between two points (Haversine formula)
  double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // Earth's radius in kilometers

    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLon = _degreesToRadians(lon2 - lon1);

    final double lat1Rad = _degreesToRadians(lat1);
    final double lat2Rad = _degreesToRadians(lat2);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1Rad) * cos(lat2Rad) * sin(dLon / 2) * sin(dLon / 2);

    final double c = 2 * asin(sqrt(a));

    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (3.14159265359 / 180);
  }
}
