import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:http/http.dart' as http;
import '../models/models.dart';
import '../services/firebase_service.dart';

/// ShopProvider manages the application state
/// including products, cart, orders, and user authentication
class ShopProvider with ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  final String _baseUrl = 'http://localhost:3000'; // Change to your IP for physical device

  List<Product> _products = [];
  List<Product> _cartItems = [];
  List<Order> _orders = [];
  
  // Randa Store state
  List<Product> _randaProducts = [];
  Map<String, dynamic>? _randaUser;
  
  firebase_auth.User? _currentUser;
  Address _shippingAddress = Address(id: '1');
  int _currentIndex = 0;
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  StreamSubscription? _ordersSubscription;

  // Sample products
  ShopProvider() {
    _products = [
      // ... existing products (kept for brevity)
      Product(
        id: '1',
        name: 'Pepsi',
        price: 15000,
        image: 'assets/images/pepsi.svg',
        description: 'Pepsi ແພັກ 12 ຂວດ',
      ),
      Product(
        id: '2',
        name: 'Beerlao',
        price: 25000,
        image: 'assets/images/beerlao.svg',
        description: 'Beerlao ແພັກ 12 ຂວດ',
      ),
      Product(
        id: '3',
        name: 'Coca Cola',
        price: 15000,
        image: 'assets/images/coca.svg',
        description: 'Coca Cola ແພັກ 12 ຂວດ',
      ),
      Product(
        id: '4',
        name: 'Sprite',
        price: 15000,
        image: 'assets/images/sprite.svg',
        description: 'Sprite ແພັກ 12 ຂວດ',
      ),
      Product(
        id: '5',
        name: 'Red Bull',
        price: 20000,
        image: 'assets/images/redbull.svg',
        description: 'Red Bull ແພັກ 6 ຂວດ',
      ),
      Product(
        id: '6',
        name: 'Water',
        price: 5000,
        image: 'assets/images/water.svg',
        description: 'ນ້ຳດື່ມ ແພັກ 12 ຂວດ',
      ),
    ];
  }

  // ========== GETTERS ==========
  List<Product> get products => _products;
  List<Product> get cartItems => _cartItems;
  List<Product> get randaProducts => _randaProducts;
  Map<String, dynamic>? get randaUser => _randaUser;
  List<Order> get orders => _orders;
  firebase_auth.User? get currentUser => _currentUser;
  Address get shippingAddress => _shippingAddress;
  int get currentIndex => _currentIndex;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  FirebaseService get firebaseService => _firebaseService;

  double get cartTotal {
    return _cartItems.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }

  int get cartItemCount {
    return _cartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  // ========== STATE MANAGEMENT ==========
  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _setSuccessMessage(String? message) {
    _successMessage = message;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSuccessMessage() {
    _successMessage = null;
    notifyListeners();
  }

  // ========== RANDA STORE API METHODS ==========

  /// Fetch all data from Randa Store API
  Future<void> fetchRandaData() async {
    try {
      _setLoading(true);
      print('🔵 [PROVIDER] Fetching Randa Store data...');

      // In a real json-server setup, these might be separate calls or one /db call
      // We'll try to fetch food, Drink, and user
      final foodResponse = await http.get(Uri.parse('$_baseUrl/food'));
      final drinkResponse = await http.get(Uri.parse('$_baseUrl/Drink'));
      final userResponse = await http.get(Uri.parse('$_baseUrl/user'));

      List<Product> tempProducts = [];

      if (foodResponse.statusCode == 200) {
        final List<dynamic> foodData = jsonDecode(foodResponse.body);
        tempProducts.addAll(foodData.map((item) => Product.fromRandaJson(item)).toList());
      }

      if (drinkResponse.statusCode == 200) {
        final List<dynamic> drinkData = jsonDecode(drinkResponse.body);
        tempProducts.addAll(drinkData.map((item) => Product.fromRandaJson(item)).toList());
      }

      if (userResponse.statusCode == 200) {
        final List<dynamic> userData = jsonDecode(userResponse.body);
        if (userData.isNotEmpty) {
          _randaUser = userData[0];
        }
      }

      _randaProducts = tempProducts;
      print('✅ [PROVIDER] Randa Store data fetched: ${_randaProducts.length} items');
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      print('❌ [PROVIDER] Randa Fetch error: $e');
      _setError('Failed to fetch store data. Ensure API is running at $_baseUrl');
      _setLoading(false);
    }
  }

  /// Add a new product to Randa Store (food or Drink)
  Future<bool> addRandaProduct(String category, String name, String priceKip) async {
    try {
      _setLoading(true);
      print('🔵 [PROVIDER] Adding to $category: $name');

      final response = await http.post(
        Uri.parse('$_baseUrl/$category'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'name': name,
          'Price': priceKip.contains('kip') ? priceKip : '${priceKip}kip',
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        print('✅ [PROVIDER] Product added successfully');
        await fetchRandaData(); // Refresh list
        return true;
      }
      
      _setError('Failed to add product: ${response.statusCode}');
      _setLoading(false);
      return false;
    } catch (e) {
      print('❌ [PROVIDER] Add product error: $e');
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Delete a product from Randa Store
  Future<bool> deleteRandaProduct(String category, String id) async {
    try {
      _setLoading(true);
      print('🔵 [PROVIDER] Deleting from $category: $id');

      final response = await http.delete(Uri.parse('$_baseUrl/$category/$id'));

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ [PROVIDER] Product deleted successfully');
        await fetchRandaData(); // Refresh list
        return true;
      }

      _setError('Failed to delete: ${response.statusCode}');
      _setLoading(false);
      return false;
    } catch (e) {
      print('❌ [PROVIDER] Delete product error: $e');
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // ========== AUTHENTICATION METHODS ==========
  
  /// Login with email and password
  Future<bool> login(String email, String password) async {
    try {
      print('🔵 [PROVIDER] Logging in with email: $email');
      
      _setLoading(true);
      _setError(null);
      
      final user = await _firebaseService.loginWithEmailAndPassword(email, password);
      
      if (user != null) {
        // Get Firebase User object for updateCurrentUser
        final firebaseUser = _firebaseService.currentUser;
        if (firebaseUser != null) {
          _currentUser = firebaseUser;
        }
        
        // Start listening to user's orders
        _listenToOrders();
        
        print('✅ [PROVIDER] Login successful: ${user.email}');
        _setLoading(false);
        notifyListeners();
        return true;
      }
      
      _setLoading(false);
      notifyListeners();
      return false;
    } catch (e) {
      print('❌ [PROVIDER] Login error: $e');
      _setLoading(false);
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  /// Register with email and password
  Future<bool> register(String email, String phone, String password) async {
    try {
      print('🔵 [PROVIDER] Registering with email: $email');
      
      _setLoading(true);
      _setError(null);
      
      final user = await _firebaseService.registerWithEmailAndPassword(email, password);
      
      if (user != null) {
        // Get Firebase User object for updateCurrentUser
        final firebaseUser = _firebaseService.currentUser;
        if (firebaseUser != null) {
          _currentUser = firebaseUser;
        }
        
        print('✅ [PROVIDER] Registration successful: ${user.email}');
        _setLoading(false);
        notifyListeners();
        return true;
      }
      
      _setLoading(false);
      notifyListeners();
      return false;
    } catch (e) {
      print('❌ [PROVIDER] Registration error: $e');
      _setLoading(false);
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  /// Update current user (used by login/register screens)
  Future<void> updateCurrentUser(firebase_auth.User? user) async {
    _currentUser = user;
    if (user != null) {
      _listenToOrders();
    }
    notifyListeners();
  }

  /// Logout
  Future<void> logout() async {
    try {
      print('🔵 [PROVIDER] Logging out user');
      
      await _firebaseService.logout();
      _ordersSubscription?.cancel();
      _currentUser = null;
      _cartItems.clear();
      _orders.clear();
      
      print('✅ [PROVIDER] Logout successful');
      notifyListeners();
    } catch (e) {
      print('❌ [PROVIDER] Logout error: $e');
      _setError(e.toString());
      notifyListeners();
    }
  }

  /// Check if user is authenticated
  bool get isAuthenticated => _currentUser != null;

  /// Get user ID
  String? get userId => _currentUser?.uid;

  // ========== ORDER MANAGEMENT ==========
  
  /// Listen to user's orders in real-time
  void _listenToOrders() {
    if (_currentUser == null) return;

    _ordersSubscription?.cancel();
    _ordersSubscription = _firebaseService.getOrdersStream(_currentUser!.uid).listen(
      (orders) {
        _orders = orders;
        notifyListeners();
      },
      onError: (error) {
        print('❌ [PROVIDER] Error fetching orders: $error');
        _setError('Error fetching orders: $error');
      },
    );
  }

  /// Add product to cart
  void addToCart(Product product) {
    final existingIndex = _cartItems.indexWhere((item) => item.id == product.id);
    if (existingIndex >= 0) {
      _cartItems[existingIndex].quantity++;
    } else {
      _cartItems.add(Product(
        id: product.id,
        name: product.name,
        price: product.price,
        image: product.image,
        quantity: 1,
      ));
    }
    print('✅ [PROVIDER] Added to cart: ${product.name}');
    notifyListeners();
  }

  /// Remove product from cart
  void removeFromCart(String productId) {
    _cartItems.removeWhere((item) => item.id == productId);
    print('✅ [PROVIDER] Removed from cart: $productId');
    notifyListeners();
  }

  /// Update cart item quantity
  void updateCartItemQuantity(String productId, int quantity) {
    final index = _cartItems.indexWhere((item) => item.id == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        _cartItems.removeAt(index);
      } else {
        _cartItems[index].quantity = quantity;
      }
      notifyListeners();
    }
  }

  /// Toggle product selection
  void toggleProductSelection(String productId) {
    final index = _products.indexWhere((item) => item.id == productId);
    if (index >= 0) {
      _products[index].isSelected = !_products[index].isSelected;
      notifyListeners();
    }
  }

  /// Update shipping address
  void updateShippingAddress(Address address) {
    _shippingAddress = address;
    notifyListeners();
  }

  // ========== ORDER OPERATIONS ==========
  
  /// Place a new order
  Future<bool> placeOrder() async {
    try {
      if (_currentUser == null) {
        _setError('User not logged in');
        return false;
      }

      if (_cartItems.isEmpty) {
        _setError('Cart is empty');
        return false;
      }

      print('🔵 [PROVIDER] Placing order for user: ${_currentUser!.uid}');

      _setLoading(true);
      _setError(null);

      final order = Order(
        id: '',
        userId: _currentUser!.uid,
        items: _cartItems.map((item) => OrderItem.fromProduct(item, item.quantity)).toList(),
        address: Address(
          id: _shippingAddress.id,
          name: _shippingAddress.name,
          province: _shippingAddress.province,
          city: _shippingAddress.city,
          village: _shippingAddress.village,
          phoneNumber: _shippingAddress.phoneNumber,
        ),
        status: OrderStatus.pending,
        createdAt: DateTime.now(),
        totalPrice: cartTotal,
      );

      await _firebaseService.saveOrder(order);
      _cartItems.clear();

      print('✅ [PROVIDER] Order placed successfully');
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      print('❌ [PROVIDER] Place order error: $e');
      _setLoading(false);
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  /// Update order address
  Future<bool> updateOrderAddress(String orderId, Address address) async {
    try {
      print('🔵 [PROVIDER] Updating order address: $orderId');
      
      _setLoading(true);
      _setError(null);
      
      await _firebaseService.updateOrderAddress(orderId, address);
      
      print('✅ [PROVIDER] Order address updated');
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      print('❌ [PROVIDER] Update order address error: $e');
      _setLoading(false);
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  /// Cancel order
  Future<bool> cancelOrder(String orderId) async {
    try {
      print('🔵 [PROVIDER] Cancelling order: $orderId');
      
      _setLoading(true);
      _setError(null);
      
      await _firebaseService.deleteOrder(orderId);
      
      print('✅ [PROVIDER] Order cancelled');
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      print('❌ [PROVIDER] Cancel order error: $e');
      _setLoading(false);
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  // ========== HELPER METHODS ==========
  
  /// Get product by ID
  Product? getProductById(String id) {
    try {
      return _products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Clear cart
  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  /// Refresh orders
  Future<void> refreshOrders() async {
    if (_currentUser == null) return;
    
    try {
      final orders = await _firebaseService.getOrders(_currentUser!.uid);
      _orders = orders;
      notifyListeners();
    } catch (e) {
      print('❌ [PROVIDER] Refresh orders error: $e');
      _setError('Error refreshing orders: $e');
    }
  }

  @override
  void dispose() {
    _ordersSubscription?.cancel();
    super.dispose();
  }
}
