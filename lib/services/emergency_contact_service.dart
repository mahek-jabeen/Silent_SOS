import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/contact.dart';

/// Service for managing emergency contacts in Firestore
/// Uses clean architecture with proper error handling
class EmergencyContactService {
  static final EmergencyContactService _instance =
      EmergencyContactService._internal();
  factory EmergencyContactService() => _instance;
  EmergencyContactService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  /// Get the emergency contacts collection reference
  CollectionReference<Map<String, dynamic>> _getContactsCollection() {
    if (currentUserId == null) {
      throw EmergencyContactException('User not authenticated');
    }
    return _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('emergency_contacts');
  }

  /// Get real-time stream of emergency contacts
  /// Returns empty stream if user is not authenticated
  /// Automatically handles errors and provides empty list on failure
  Stream<List<Contact>> getEmergencyContactsStream() {
    if (currentUserId == null) {
      return Stream.value([]);
    }

    try {
      return _getContactsCollection()
          .orderBy('createdAt', descending: false)
          .snapshots()
          .map((snapshot) {
        try {
          return snapshot.docs
              .map((doc) {
                try {
                  return _documentToContact(doc);
                } catch (e) {
                  print('Error parsing contact document ${doc.id}: $e');
                  // Return a placeholder or skip invalid documents
                  return null;
                }
              })
              .whereType<Contact>()
              .toList(); // Filter out nulls
        } catch (e) {
          print('Error processing contacts snapshot: $e');
          return <Contact>[];
        }
      }).handleError((error) {
        print('Stream error: $error');
        // Return empty list instead of throwing to prevent stream cancellation
        return <Contact>[];
      });
    } catch (e) {
      print('Failed to create contacts stream: $e');
      // Return empty stream instead of throwing
      return Stream.value(<Contact>[]);
    }
  }

  /// Get a single emergency contact by ID
  /// Returns null if not found or user not authenticated
  Future<Contact?> getEmergencyContact(String contactId) async {
    if (currentUserId == null) {
      throw EmergencyContactException('User not authenticated');
    }

    if (contactId.isEmpty) {
      throw EmergencyContactException('Contact ID is required');
    }

    try {
      final doc = await _getContactsCollection().doc(contactId).get();
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return _documentToContact(doc);
    } on EmergencyContactException {
      rethrow;
    } on FirebaseException catch (e) {
      throw EmergencyContactException(
          'Firebase error: ${e.message ?? 'Unknown error'}');
    } catch (e) {
      throw EmergencyContactException('Failed to get contact: ${e.toString()}');
    }
  }

  /// Add a new emergency contact
  /// Throws EmergencyContactException on error
  Future<void> addEmergencyContact(Contact contact) async {
    if (currentUserId == null) {
      throw EmergencyContactException('User not authenticated');
    }

    try {
      // Validate contact data
      _validateContact(contact);

      // If setting as primary, remove primary from all other contacts
      if (contact.isPrimary) {
        await _removePrimaryFromAll();
      }

      // Generate document ID if not provided
      final contactId =
          contact.id.isEmpty ? _getContactsCollection().doc().id : contact.id;

      // Add contact to Firestore
      await _getContactsCollection().doc(contactId).set({
        'name': contact.name.trim(),
        'phoneNumber': contact.phoneNumber.trim(),
        'type': contact.type.toString().split('.').last,
        'isEnabled': contact.isEnabled,
        'isPrimary': contact.isPrimary,
        'relation': contact.relation.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: false));
    } on EmergencyContactException {
      rethrow;
    } on FirebaseException catch (e) {
      throw EmergencyContactException(
          'Firebase error: ${e.message ?? 'Unknown error'}');
    } catch (e) {
      throw EmergencyContactException('Failed to add contact: ${e.toString()}');
    }
  }

  /// Update an existing emergency contact
  /// Throws EmergencyContactException on error
  Future<void> updateEmergencyContact(Contact contact) async {
    if (currentUserId == null) {
      throw EmergencyContactException('User not authenticated');
    }

    try {
      // Validate contact data
      _validateContact(contact);

      // Check if contact exists
      final docRef = _getContactsCollection().doc(contact.id);
      final doc = await docRef.get();
      if (!doc.exists) {
        throw EmergencyContactException('Contact not found');
      }

      // If setting as primary, remove primary from all other contacts
      if (contact.isPrimary) {
        await _removePrimaryFromAll(excludeId: contact.id);
      }

      // Update contact in Firestore
      await docRef.update({
        'name': contact.name.trim(),
        'phoneNumber': contact.phoneNumber.trim(),
        'type': contact.type.toString().split('.').last,
        'isEnabled': contact.isEnabled,
        'isPrimary': contact.isPrimary,
        'relation': contact.relation.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on EmergencyContactException {
      rethrow;
    } on FirebaseException catch (e) {
      throw EmergencyContactException(
          'Firebase error: ${e.message ?? 'Unknown error'}');
    } catch (e) {
      throw EmergencyContactException(
          'Failed to update contact: ${e.toString()}');
    }
  }

  /// Delete an emergency contact
  /// Throws EmergencyContactException on error
  Future<void> deleteEmergencyContact(String contactId) async {
    if (currentUserId == null) {
      throw EmergencyContactException('User not authenticated');
    }

    if (contactId.isEmpty) {
      throw EmergencyContactException('Contact ID is required');
    }

    try {
      final docRef = _getContactsCollection().doc(contactId);
      final doc = await docRef.get();
      if (!doc.exists) {
        throw EmergencyContactException('Contact not found');
      }

      await docRef.delete();
    } on EmergencyContactException {
      rethrow;
    } on FirebaseException catch (e) {
      throw EmergencyContactException(
          'Firebase error: ${e.message ?? 'Unknown error'}');
    } catch (e) {
      throw EmergencyContactException(
          'Failed to delete contact: ${e.toString()}');
    }
  }

  /// Set a contact as primary (removes primary from others)
  /// Throws EmergencyContactException on error
  Future<void> setPrimaryContact(String contactId) async {
    if (currentUserId == null) {
      throw EmergencyContactException('User not authenticated');
    }

    if (contactId.isEmpty) {
      throw EmergencyContactException('Contact ID is required');
    }

    try {
      // Verify contact exists
      final docRef = _getContactsCollection().doc(contactId);
      final doc = await docRef.get();
      if (!doc.exists) {
        throw EmergencyContactException('Contact not found');
      }

      // Remove primary from all contacts
      await _removePrimaryFromAll(excludeId: contactId);

      // Set this contact as primary
      await docRef.update({
        'isPrimary': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on EmergencyContactException {
      rethrow;
    } on FirebaseException catch (e) {
      throw EmergencyContactException(
          'Firebase error: ${e.message ?? 'Unknown error'}');
    } catch (e) {
      throw EmergencyContactException(
          'Failed to set primary contact: ${e.toString()}');
    }
  }

  /// Remove primary status from all contacts (except excluded one)
  Future<void> _removePrimaryFromAll({String? excludeId}) async {
    try {
      final snapshot = await _getContactsCollection().get();
      final batch = _firestore.batch();

      for (final doc in snapshot.docs) {
        if (doc.id != excludeId && doc.data()['isPrimary'] == true) {
          batch.update(doc.reference, {
            'isPrimary': false,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      if (snapshot.docs.any(
          (doc) => doc.id != excludeId && doc.data()['isPrimary'] == true)) {
        await batch.commit();
      }
    } catch (e) {
      // Log but don't throw - this is a helper function
      print('Warning: Could not remove primary status: $e');
    }
  }

  /// Convert Firestore document to Contact model
  /// Throws EmergencyContactException if data is invalid
  Contact _documentToContact(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      throw EmergencyContactException(
          'Contact data is null for document ${doc.id}');
    }

    try {
      return Contact(
        id: doc.id,
        name: data['name']?.toString().trim() ?? '',
        phoneNumber: data['phoneNumber']?.toString().trim() ?? '',
        type: ContactType.values.firstWhere(
          (e) =>
              e.toString().split('.').last ==
              (data['type']?.toString() ?? 'call'),
          orElse: () => ContactType.call,
        ),
        isEnabled: data['isEnabled'] as bool? ?? true,
        isPrimary: data['isPrimary'] as bool? ?? false,
        relation: data['relation']?.toString().trim() ?? 'Contact',
      );
    } catch (e) {
      throw EmergencyContactException(
          'Error parsing contact data for document ${doc.id}: ${e.toString()}');
    }
  }

  /// Validate contact data before saving
  void _validateContact(Contact contact) {
    if (contact.name.trim().isEmpty) {
      throw EmergencyContactException('Contact name is required');
    }
    if (contact.name.trim().length < 2) {
      throw EmergencyContactException(
          'Contact name must be at least 2 characters');
    }
    if (contact.phoneNumber.trim().isEmpty) {
      throw EmergencyContactException('Phone number is required');
    }
    // Remove non-digits for validation
    final digitsOnly = contact.phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.length < 10) {
      throw EmergencyContactException(
          'Phone number must be at least 10 digits');
    }
    if (contact.relation.trim().isEmpty) {
      throw EmergencyContactException('Relation is required');
    }
  }
}

/// Custom exception for emergency contact operations
class EmergencyContactException implements Exception {
  final String message;
  EmergencyContactException(this.message);

  @override
  String toString() => 'EmergencyContactException: $message';
}
