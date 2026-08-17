import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../models/order.dart';
import '../models/address.dart';
import '../models/user.dart' as app_user;
import 'auth_service.dart';

/// FirebaseService handles Firebase operations for the app
/// including authentication, orders, and user data management
class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth Stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ========== AUTHENTICATION (Login) ==========
  
  /// Login with email and password using AuthService
  Future<app_user.User> loginWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      print('🔵 [FIREBASE_SERVICE] Logging in: $email');

      // Use AuthService for authentication with detailed error logging
      final result = await _authService.signIn(email, password);

      if (result['success'] != true) {
        throw Exception(result['message'] ?? 'Authentication failed');
      }

      User? user = result['user'];

      if (user == null) {
        throw Exception('Authentication failed: user is null');
      }

      // Fetch user data from Firestore
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      if (userDoc.exists) {
        final data = userDoc.data() as Map<String, dynamic>;
        return app_user.User(
          id: user.uid,
          username: data['username'] ?? email,
          phoneNumber: data['phoneNumber'] ?? email,
          email: data['email'] ?? email,
          profilePicture: data['profilePicture'],
        );
      } else {
        // Create new user document if doesn't exist
        final newUser = app_user.User(
          id: user.uid,
          username: email,
          phoneNumber: email,
        );
        await _firestore.collection('users').doc(user.uid).set({
          'username': email,
          'phoneNumber': email,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        });
        return newUser;
      }
    } catch (e) {
      print('❌ [FIREBASE_SERVICE] Login error: $e');
      rethrow;
    }
  }

  /// Register with email and password using AuthService
  Future<app_user.User> registerWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      print('🔵 [FIREBASE_SERVICE] Registering: $email');

      // Use AuthService for registration with detailed error logging
      final result = await _authService.signUp(email, password);

      if (result['success'] != true) {
        throw Exception(result['message'] ?? 'Registration failed');
      }

      User? user = result['user'];

      if (user == null) {
        throw Exception('Registration failed: user is null');
      }

      // User data is already saved by AuthService, fetch it
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      if (userDoc.exists) {
        final data = userDoc.data() as Map<String, dynamic>;
        return app_user.User(
          id: user.uid,
          username: data['username'] ?? email,
          phoneNumber: data['phoneNumber'] ?? email,
          email: data['email'] ?? email,
          profilePicture: data['profilePicture'],
        );
      }

      return app_user.User(
        id: user.uid,
        username: email,
        phoneNumber: email,
        email: email,
      );
    } catch (e) {
      print('❌ [FIREBASE_SERVICE] Register error: $e');
      rethrow;
    }
  }

  /// Logout using AuthService
  Future<void> logout() async {
    try {
      print('🔵 [FIREBASE_SERVICE] Logging out user: ${currentUser?.email}');
      await _authService.signOut();
      print('✅ [FIREBASE_SERVICE] User logged out successfully');
    } catch (e) {
      print('❌ [FIREBASE_SERVICE] Logout error: $e');
      rethrow;
    }
  }

  /// Reset password
  Future<Map<String, dynamic>> resetPassword(String email) async {
    return await _authService.resetPassword(email);
  }

  // ========== CREATE: Save Order to Firestore ==========
  /// Save a new order to Firestore
  Future<String> saveOrder(Order order) async {
    try {
      print('🔵 [FIREBASE_SERVICE] Saving order for user: ${order.userId}');
      print('📦 Order items: ${order.items.length}');
      print('💰 Total amount: ${order.totalPrice}');

      final orderData = order.toMap();
      final docRef = await _firestore.collection('orders').add(orderData);

      print('✅ [FIREBASE_SERVICE] Order saved with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ [FIREBASE_SERVICE] Save order error: $e');
      throw Exception('Failed to save order: $e');
    }
  }

  /// Create order (alias for saveOrder)
  Future<String> createOrder(Order order) async {
    return await saveOrder(order);
  }

  // ========== READ: Get Orders Stream (Real-time) ==========
  Stream<List<Order>> getOrdersStream(String userId) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Order.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<List<Order>> getOrders(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return Order.fromMap(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      print('❌ [FIREBASE_SERVICE] Get orders error: $e');
      return [];
    }
  }

  // ========== UPDATE: Update Order Address ==========
  Future<void> updateOrderAddress(
    String orderId,
    Address address,
  ) async {
    try {
      print('🔵 [FIREBASE_SERVICE] Updating order address: $orderId');
      
      await _firestore.collection('orders').doc(orderId).update({
        'address': address.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      print('✅ [FIREBASE_SERVICE] Order address updated');
    } catch (e) {
      print('❌ [FIREBASE_SERVICE] Update order address error: $e');
      throw Exception('Failed to update address: $e');
    }
  }

  // ========== UPDATE: Update Order Status ==========
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      print('🔵 [FIREBASE_SERVICE] Updating order status: $orderId to ${status.name}');
      
      await _firestore.collection('orders').doc(orderId).update({
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      print('✅ [FIREBASE_SERVICE] Order status updated');
    } catch (e) {
      print('❌ [FIREBASE_SERVICE] Update order status error: $e');
      throw Exception('Failed to update status: $e');
    }
  }

  // ========== DELETE: Cancel/Delete Order ==========
  Future<void> deleteOrder(String orderId) async {
    try {
      print('🔵 [FIREBASE_SERVICE] Deleting order: $orderId');
      
      await _firestore.collection('orders').doc(orderId).delete();
      
      print('✅ [FIREBASE_SERVICE] Order deleted');
    } catch (e) {
      print('❌ [FIREBASE_SERVICE] Delete order error: $e');
      throw Exception('Failed to delete order: $e');
    }
  }

  // ========== Helper: Get single order ==========
  Future<Order?> getOrder(String orderId) async {
    try {
      final doc = await _firestore.collection('orders').doc(orderId).get();
      if (doc.exists) {
        return Order.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      print('❌ [FIREBASE_SERVICE] Get order error: $e');
      return null;
    }
  }

  // ========== Helper: Get user data ==========
  Future<app_user.User?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return app_user.User(
          id: uid,
          username: data['username'] ?? '',
          phoneNumber: data['phoneNumber'] ?? '',
          email: data['email'] ?? '',
          profilePicture: data['profilePicture'],
        );
      }
      return null;
    } catch (e) {
      print('❌ [FIREBASE_SERVICE] Get user data error: $e');
      return null;
    }
  }

  // ========== Helper: Update user data ==========
  Future<void> updateUserData(String uid, Map<String, dynamic> data) async {
    try {
      data['updatedAt'] = FieldValue.serverTimestamp();
      await _firestore.collection('users').doc(uid).update(data);
      print('✅ [FIREBASE_SERVICE] User data updated');
    } catch (e) {
      print('❌ [FIREBASE_SERVICE] Update user data error: $e');
      rethrow;
    }
  }
}
