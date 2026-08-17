import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// AuthService handles Firebase Authentication operations
/// with comprehensive error handling and detailed error messages
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get current authenticated user
  User? get currentUser => _auth.currentUser;

  /// Get auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign up a new user with email and password
  ///
  /// Returns a map with 'success' bool and 'message'/'user' data
  /// 
  /// Usage:
  /// ```dart
  /// final result = await authService.signUp('user@example.com', 'password123');
  /// if (result['success']) {
  ///   print('Registered: ${result['user']}');
  /// } else {
  ///   print('Error: ${result['message']}');
  /// }
  /// ```
  Future<Map<String, dynamic>> signUp(String email, String password) async {
    try {
      print('🔵 [AUTH] Attempting to register user: $email');

      // Validate email format
      if (!_isValidEmail(email)) {
        print('❌ [AUTH] Invalid email format: $email');
        return {
          'success': false,
          'message': 'Invalid email format. Please enter a valid email address.',
          'errorCode': 'invalid-email-format',
        };
      }

      // Validate password strength
      if (password.length < 6) {
        print('❌ [AUTH] Password too weak: ${password.length} characters');
        return {
          'success': false,
          'message': 'Password must be at least 6 characters long.',
          'errorCode': 'weak-password',
        };
      }

      // Create user with Firebase Auth
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;

      if (user != null) {
        // Save user data to Firestore
        await _saveUserToFirestore(user, email);

        print('✅ [AUTH] User registered successfully: ${user.email}');
        print('📝 [AUTH] User UID: ${user.uid}');

        return {
          'success': true,
          'message': 'Registration successful!',
          'user': user,
          'uid': user.uid,
          'email': user.email,
        };
      }

      print('❌ [AUTH] User registration failed: user is null');
      return {
        'success': false,
        'message': 'Registration failed. Please try again.',
        'errorCode': 'unknown-error',
      };
    } on FirebaseAuthException catch (e) {
      print('❌ [AUTH] FirebaseAuthException during sign up:');
      print('   Error Code: ${e.code}');
      print('   Error Message: ${e.message}');

      final errorMessage = _getSignUpErrorMessage(e.code);
      
      // Print user-friendly message
      print('⚠️ [AUTH] ${errorMessage}');

      return {
        'success': false,
        'message': errorMessage,
        'errorCode': e.code,
        'exception': e,
      };
    } catch (e) {
      print('❌ [AUTH] Unexpected error during sign up: $e');
      return {
        'success': false,
        'message': 'An unexpected error occurred. Please try again.',
        'errorCode': 'unexpected-error',
        'exception': e,
      };
    }
  }

  /// Sign in an existing user with email and password
  ///
  /// Returns a map with 'success' bool and 'message'/'user' data
  ///
  /// Usage:
  /// ```dart
  /// final result = await authService.signIn('user@example.com', 'password123');
  /// if (result['success']) {
  ///   print('Logged in: ${result['user']}');
  /// } else {
  ///   print('Error: ${result['message']}');
  /// }
  /// ```
  Future<Map<String, dynamic>> signIn(String email, String password) async {
    try {
      print('🔵 [AUTH] Attempting to sign in user: $email');

      // Validate email format
      if (!_isValidEmail(email)) {
        print('❌ [AUTH] Invalid email format: $email');
        return {
          'success': false,
          'message': 'Invalid email format. Please enter a valid email address.',
          'errorCode': 'invalid-email-format',
        };
      }

      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;

      if (user != null) {
        print('✅ [AUTH] User signed in successfully: ${user.email}');
        print('📝 [AUTH] User UID: ${user.uid}');

        return {
          'success': true,
          'message': 'Login successful!',
          'user': user,
          'uid': user.uid,
          'email': user.email,
        };
      }

      print('❌ [AUTH] User sign in failed: user is null');
      return {
        'success': false,
        'message': 'Login failed. Please try again.',
        'errorCode': 'unknown-error',
      };
    } on FirebaseAuthException catch (e) {
      print('❌ [AUTH] FirebaseAuthException during sign in:');
      print('   Error Code: ${e.code}');
      print('   Error Message: ${e.message}');

      final errorMessage = _getSignInErrorMessage(e.code);
      
      // Print user-friendly message
      print('⚠️ [AUTH] ${errorMessage}');

      return {
        'success': false,
        'message': errorMessage,
        'errorCode': e.code,
        'exception': e,
      };
    } catch (e) {
      print('❌ [AUTH] Unexpected error during sign in: $e');
      return {
        'success': false,
        'message': 'An unexpected error occurred. Please try again.',
        'errorCode': 'unexpected-error',
        'exception': e,
      };
    }
  }

  /// Sign out the current user
  Future<void> signOut() async {
    try {
      final email = _auth.currentUser?.email;
      await _auth.signOut();
      print('✅ [AUTH] User signed out successfully: $email');
    } catch (e) {
      print('❌ [AUTH] Error during sign out: $e');
      rethrow;
    }
  }

  /// Reset password for a user
  Future<Map<String, dynamic>> resetPassword(String email) async {
    try {
      print('🔵 [AUTH] Sending password reset email to: $email');
      
      await _auth.sendPasswordResetEmail(email: email);
      
      print('✅ [AUTH] Password reset email sent to: $email');
      
      return {
        'success': true,
        'message': 'Password reset email sent. Please check your inbox.',
      };
    } on FirebaseAuthException catch (e) {
      print('❌ [AUTH] FirebaseAuthException during password reset:');
      print('   Error Code: ${e.code}');
      print('   Error Message: ${e.message}');

      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No user found with this email address.';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address format.';
          break;
        default:
          errorMessage = 'Failed to send reset email. Please try again.';
      }

      return {
        'success': false,
        'message': errorMessage,
        'errorCode': e.code,
      };
    } catch (e) {
      print('❌ [AUTH] Unexpected error during password reset: $e');
      return {
        'success': false,
        'message': 'An unexpected error occurred. Please try again.',
        'errorCode': 'unexpected-error',
      };
    }
  }

  /// Check if user is currently authenticated
  bool get isSignedIn => _auth.currentUser != null;

  /// Get user role from Firestore
  Future<String?> getUserRole(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return data['role'] ?? 'user';
      }
      return 'user';
    } catch (e) {
      print('❌ [AUTH] Error getting user role: $e');
      return null;
    }
  }

  /// Update user data in Firestore
  Future<Map<String, dynamic>> updateUserData(
    String uid,
    Map<String, dynamic> data,
  ) async {
    try {
      data['updatedAt'] = FieldValue.serverTimestamp();
      await _firestore.collection('users').doc(uid).update(data);
      print('✅ [AUTH] User data updated successfully for UID: $uid');
      
      return {
        'success': true,
        'message': 'Profile updated successfully!',
      };
    } catch (e) {
      print('❌ [AUTH] Error updating user data: $e');
      return {
        'success': false,
        'message': 'Failed to update profile. Please try again.',
        'errorCode': 'update-failed',
      };
    }
  }

  /// Get user data from Firestore
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('❌ [AUTH] Error getting user data: $e');
      return null;
    }
  }

  // ========== PRIVATE HELPER METHODS ==========

  /// Validate email format
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  /// Save user data to Firestore
  Future<void> _saveUserToFirestore(User user, String email) async {
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'email': email,
        'phoneNumber': email, // Using email as phone for compatibility
        'username': email.split('@').first, // Use email prefix as username
        'uid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'role': 'user',
      });
      print('✅ [AUTH] User data saved to Firestore');
    } catch (e) {
      print('⚠️ [AUTH] Failed to save user data to Firestore: $e');
      // Don't throw - user was created successfully
    }
  }

  /// Get user-friendly error message for sign up errors
  String _getSignUpErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'weak-password':
        return 'Password must be at least 6 characters long.';
      case 'email-already-in-use':
        return 'This email address is already registered. Please login or use a different email.';
      case 'invalid-email':
        return 'Invalid email address format. Please enter a valid email.';
      case 'operation-not-allowed':
        return 'Email/Password authentication is not enabled. Please contact support.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return 'Registration failed. Please try again.';
    }
  }

  /// Get user-friendly error message for sign in errors
  String _getSignInErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return 'No account found with this email address. Please register first.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Invalid email address format.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'user-token-expired':
        return 'Your session has expired. Please login again.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return 'Login failed. Please try again.';
    }
  }
}
