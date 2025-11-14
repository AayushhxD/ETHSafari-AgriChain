// lib/services/firebase_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'security_service.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Initialize Firebase
  static Future<void> initialize() async {
    await Firebase.initializeApp();
    await SecurityService.initialize();
  }

  // Sign up with email and password
  static Future<UserCredential> signUp({
    required String email,
    required String password,
    required String name,
    required String userType,
  }) async {
    try {
      // Validate inputs
      if (!SecurityService.isValidEmail(email)) {
        throw Exception('Invalid email format');
      }
      if (!SecurityService.isValidPassword(password)) {
        throw Exception(
          'Password must be at least 8 characters with uppercase, lowercase, number and special character',
        );
      }

      // Sanitize inputs
      final sanitizedName = SecurityService.sanitizeInput(name);
      final sanitizedEmail = SecurityService.sanitizeInput(email);

      // Create user account
      final UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: sanitizedEmail,
            password: password,
          );

      // Update display name
      await userCredential.user?.updateDisplayName(sanitizedName);

      // Store additional user data in Firestore with security
      final userData = {
        'uid': userCredential.user!.uid,
        'name': sanitizedName,
        'email': sanitizedEmail,
        'role': userType,
        'createdAt': FieldValue.serverTimestamp(),
        'walletConnected': false,
        'lastLogin': FieldValue.serverTimestamp(),
        'accountStatus': 'active',
        'securityLevel': 'standard',
      };

      await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .set(userData);

      // Store user data securely
      await SecurityService.saveUserData(userData);

      print('User signed up successfully: ${userCredential.user!.email}');
      return userCredential;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('Signup error: $e');
      throw Exception('Signup failed: $e');
    }
  }

  // Sign in with email and password
  static Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      // Validate inputs
      if (!SecurityService.isValidEmail(email)) {
        throw Exception('Invalid email format');
      }

      // Sanitize inputs
      final sanitizedEmail = SecurityService.sanitizeInput(email);

      final UserCredential userCredential = await _auth
          .signInWithEmailAndPassword(
            email: sanitizedEmail,
            password: password,
          );

      // Update last login time
      await _firestore.collection('users').doc(userCredential.user!.uid).update(
        {'lastLogin': FieldValue.serverTimestamp()},
      );

      // Get and store user data securely
      final userData = await getUserData(userCredential.user!.uid);
      if (userData != null) {
        await SecurityService.saveUserData(userData);
      }

      print('User signed in successfully: ${userCredential.user!.email}');
      return userCredential;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('Login error: $e');
      throw Exception('Login failed: $e');
    }
  }

  // Get current user
  static User? getCurrentUser() {
    return _auth.currentUser;
  }

  // Get user data from Firestore
  static Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      return doc.data();
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }

  // Update user wallet address
  static Future<void> updateWalletAddress(
    String uid,
    String walletAddress,
  ) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'walletAddress': walletAddress,
        'walletConnected': true,
        'walletConnectedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating wallet address: $e');
      rethrow;
    }
  }

  // Sign out
  static Future<void> signOut() async {
    await _auth.signOut();
  }

  // Check if user is logged in
  static bool isUserLoggedIn() {
    return _auth.currentUser != null;
  }

  // Get user role
  static Future<String> getUserRole() async {
    final user = getCurrentUser();
    if (user == null) return 'guest';

    final userData = await getUserData(user.uid);
    return userData?['role'] ?? 'guest';
  }

  // Handle Firebase Auth exceptions
  static String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return e.message ?? 'An authentication error occurred.';
    }
  }

  // Reset password
  static Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Delete account
  static Future<void> deleteAccount() async {
    try {
      final user = getCurrentUser();
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).delete();
        await user.delete();
      }
    } catch (e) {
      print('Error deleting account: $e');
      rethrow;
    }
  }
}
