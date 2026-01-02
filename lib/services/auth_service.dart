import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update last login time
      await _updateUserLastLogin(result.user!.uid);

      return result;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      // Handle network errors and other exceptions
      if (e.toString().contains('network') ||
          e.toString().contains('timeout') ||
          e.toString().contains('reCAPTCHA')) {
        throw 'Network error: Please check your internet connection. If using an emulator, ensure it has internet access.';
      }
      throw 'Login failed: ${e.toString()}';
    }
  }

  // Register with email and password
  Future<UserCredential?> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name (non-blocking)
      result.user!.updateDisplayName(name).catchError((e) {
        print('Warning: Could not update display name: $e');
      });

      // Create user document in Firestore (non-blocking - don't fail auth if Firestore fails)
      _createUserDocument(result.user!, name: name).catchError((e) {
        print('Warning: Could not create user document in Firestore: $e');
        print(
            'Note: Enable Firestore API in Google Cloud Console if this persists.');
      });

      return result;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      // Handle network errors and other exceptions
      if (e.toString().contains('network') ||
          e.toString().contains('timeout') ||
          e.toString().contains('reCAPTCHA')) {
        throw 'Network error: Please check your internet connection and try again.';
      }
      throw 'Registration failed: ${e.toString()}';
    }
  }

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final UserCredential result =
          await _auth.signInWithCredential(credential);

      // Create user document if it doesn't exist (non-blocking)
      _createUserDocumentIfNotExists(result.user!).catchError((e) {
        print('Warning: Could not create/update user document: $e');
      });

      return result;
    } catch (e) {
      throw 'Google sign-in failed: $e';
    }
  }

  // Sign in with phone number
  Future<void> signInWithPhoneNumber({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          onError(_handleAuthException(e));
        },
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // Auto-resolution timeout
        },
      );
    } catch (e) {
      onError('Phone verification failed: $e');
    }
  }

  // Verify phone code
  Future<UserCredential?> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      final UserCredential result =
          await _auth.signInWithCredential(credential);

      // Create user document if it doesn't exist (non-blocking)
      _createUserDocumentIfNotExists(result.user!).catchError((e) {
        print('Warning: Could not create/update user document: $e');
      });

      return result;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
    } catch (e) {
      throw 'Sign out failed: $e';
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Update user profile
  Future<void> updateUserProfile({
    String? displayName,
    String? photoURL,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.updateDisplayName(displayName);
        if (photoURL != null) {
          await user.updatePhotoURL(photoURL);
        }

        // Update Firestore document
        await _firestore.collection('users').doc(user.uid).update({
          if (displayName != null) 'name': displayName,
          if (photoURL != null) 'photoURL': photoURL,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      throw 'Profile update failed: $e';
    }
  }

  // Create user document in Firestore
  Future<void> _createUserDocument(User user, {String? name}) async {
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email,
        'name': name ?? user.displayName ?? 'User',
        'phoneNumber': user.phoneNumber,
        'photoURL': user.photoURL,
        'createdAt': FieldValue.serverTimestamp(),
        'lastLoginAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });
    } catch (e) {
      // Don't throw - auth succeeded, Firestore is optional
      print('Warning: Could not create user document in Firestore: $e');
      if (e.toString().contains('PERMISSION_DENIED') ||
          e.toString().contains('API has not been used')) {
        print('⚠️ Firestore API is not enabled. Enable it at:');
        print(
            'https://console.developers.google.com/apis/api/firestore.googleapis.com/overview?project=silent-sos-c6443');
      }
    }
  }

  // Create user document if it doesn't exist
  Future<void> _createUserDocumentIfNotExists(User user) async {
    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (!doc.exists) {
        await _createUserDocument(user);
      } else {
        // Update last login time
        await _updateUserLastLogin(user.uid);
      }
    } catch (e) {
      // Don't throw - auth succeeded, Firestore is optional
      print('Warning: Could not check/create user document: $e');
      if (e.toString().contains('PERMISSION_DENIED') ||
          e.toString().contains('API has not been used')) {
        print('⚠️ Firestore API is not enabled. Enable it at:');
        print(
            'https://console.developers.google.com/apis/api/firestore.googleapis.com/overview?project=silent-sos-c6443');
      }
    }
  }

  // Update last login time
  Future<void> _updateUserLastLogin(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'lastLoginAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Don't throw - this is a non-critical operation
      print('Warning: Could not update last login time: $e');
      if (e.toString().contains('PERMISSION_DENIED') ||
          e.toString().contains('API has not been used')) {
        print('⚠️ Firestore API is not enabled. Enable it at:');
        print(
            'https://console.developers.google.com/apis/api/firestore.googleapis.com/overview?project=silent-sos-c6443');
      }
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not allowed.';
      case 'invalid-verification-code':
        return 'Invalid verification code.';
      case 'invalid-verification-id':
        return 'Invalid verification ID.';
      case 'quota-exceeded':
        return 'SMS quota exceeded. Please try again later.';
      default:
        return 'Authentication failed: ${e.message}';
    }
  }
}
