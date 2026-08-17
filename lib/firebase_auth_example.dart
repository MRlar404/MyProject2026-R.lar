// ============================================================================
// FIREBASE AUTHENTICATION - COMPLETE EXAMPLE
// ============================================================================
// This file demonstrates the complete Firebase Auth integration
// Copy these patterns into your existing files
// ============================================================================

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ============================================================================
// PART 1: MAIN.DART - FIREBASE INITIALIZATION
// ============================================================================
/*
void main() async {
  // ✅ CRITICAL: Initialize Flutter binding before Firebase
  WidgetsFlutterBinding.ensureInitialized();
  
  // ✅ Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: LoginScreen(),
    );
  }
}
*/

// ============================================================================
// PART 2: AUTH SERVICE CLASS
// ============================================================================

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // GET CURRENT USER
  User? get currentUser => _auth.currentUser;

  // GET AUTH STATE CHANGES
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // --------------------------------------------------------------------------
  // SIGN UP - Register new user
  // --------------------------------------------------------------------------
  Future<User?> signUp(String email, String password) async {
    try {
      print('🔵 Attempting to register: $email');

      // Create user with Firebase Auth
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;

      if (user != null) {
        // Save user data to Firestore
        await _firestore.collection('users').doc(user.uid).set({
          'email': email,
          'phoneNumber': email, // Using email as phone for compatibility
          'username': email.split('@').first, // Use email prefix as username
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        print('✅ User registered successfully: ${user.email}');
        print('📝 User UID: ${user.uid}');
        return user;
      }

      return null;
    } on FirebaseAuthException catch (e) {
      // Print specific error codes for debugging
      print('❌ FirebaseAuthException during sign up:');
      print('   Error Code: ${e.code}');
      print('   Error Message: ${e.message}');

      // Handle specific error codes
      switch (e.code) {
        case 'weak-password':
          print('⚠️ The password provided is too weak.');
          break;
        case 'email-already-in-use':
          print('⚠️ An account already exists for that email.');
          break;
        case 'invalid-email':
          print('⚠️ The email address is not valid.');
          break;
        case 'operation-not-allowed':
          print('⚠️ Email/password accounts are not enabled.');
          break;
        case 'user-disabled':
          print('⚠️ This user account has been disabled.');
          break;
        case 'too-many-requests':
          print('⚠️ Too many requests. Try again later.');
          break;
        default:
          print('⚠️ Unknown error occurred.');
      }

      rethrow;
    } catch (e) {
      print('❌ Unexpected error during sign up: $e');
      rethrow;
    }
  }

  // --------------------------------------------------------------------------
  // SIGN IN - Login existing user
  // --------------------------------------------------------------------------
  Future<User?> signIn(String email, String password) async {
    try {
      print('🔵 Attempting to login: $email');

      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;

      if (user != null) {
        print('✅ User signed in successfully: ${user.email}');
        print('📝 User UID: ${user.uid}');
        return user;
      }

      return null;
    } on FirebaseAuthException catch (e) {
      // Print specific error codes for debugging
      print('❌ FirebaseAuthException during sign in:');
      print('   Error Code: ${e.code}');
      print('   Error Message: ${e.message}');

      // Handle specific error codes
      switch (e.code) {
        case 'user-not-found':
          print('⚠️ No user found for that email.');
          break;
        case 'wrong-password':
          print('⚠️ Wrong password provided for that user.');
          break;
        case 'invalid-email':
          print('⚠️ The email address is not valid.');
          break;
        case 'user-disabled':
          print('⚠️ This user account has been disabled.');
          break;
        case 'too-many-requests':
          print('⚠️ Too many requests. Try again later.');
          break;
        case 'user-token-expired':
          print('⚠️ User token has expired.');
          break;
        default:
          print('⚠️ Unknown error occurred.');
      }

      rethrow;
    } catch (e) {
      print('❌ Unexpected error during sign in: $e');
      rethrow;
    }
  }

  // --------------------------------------------------------------------------
  // SIGN OUT
  // --------------------------------------------------------------------------
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      print('✅ User signed out successfully');
    } catch (e) {
      print('❌ Error during sign out: $e');
      rethrow;
    }
  }
}

// ============================================================================
// PART 3: UI - LOGIN/REGISTER SCREEN WITH TEXTEDITINGCONTROLLER
// ============================================================================

class LoginRegisterScreen extends StatefulWidget {
  @override
  State<LoginRegisterScreen> createState() => _LoginRegisterScreenState();
}

class _LoginRegisterScreenState extends State<LoginRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authService = AuthService();
  
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLogin = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // --------------------------------------------------------------------------
  // HANDLE LOGIN
  // --------------------------------------------------------------------------
  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        User? user = await _authService.signIn(
          _emailController.text,
          _passwordController.text,
        );

        if (user != null) {
          print('✅ Login successful!');
          print('   User ID: ${user.uid}');
          print('   Email: ${user.email}');

          if (mounted) {
            Navigator.of(context).pushReplacementNamed('/home');
          }
        }
      } catch (e) {
        print('❌ Login failed: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Login failed: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  // --------------------------------------------------------------------------
  // HANDLE REGISTER
  // --------------------------------------------------------------------------
  void _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      // Check password match
      if (_passwordController.text != _confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Passwords do not match'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() => _isLoading = true);

      try {
        User? user = await _authService.signUp(
          _emailController.text,
          _passwordController.text,
        );

        if (user != null) {
          print('✅ Registration successful!');
          print('   User ID: ${user.uid}');
          print('   Email: ${user.email}');
          print('   Check Firebase Console: https://console.firebase.google.com/');

          if (mounted) {
            Navigator.of(context).pushReplacementNamed('/home');
          }
        }
      } catch (e) {
        print('❌ Registration failed: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Registration failed: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  // --------------------------------------------------------------------------
  // BUILD UI
  // --------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isLogin ? 'Login' : 'Register'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              
              // Title
              Text(
                _isLogin ? 'Welcome Back' : 'Create Account',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              
              // Email Field
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  hintText: 'user@example.com',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter email';
                  }
                  // Email format validation
                  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                  if (!emailRegex.hasMatch(value)) {
                    return 'Invalid email format';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Password Field
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                  hintText: '••••••••',
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Confirm Password (Register only)
              if (!_isLogin) ...[
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  decoration: InputDecoration(
                    labelText: 'Confirm Password',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                      },
                    ),
                    hintText: '••••••••',
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
              ],
              
              // Login/Register Button
              ElevatedButton(
                onPressed: _isLoading ? null : (_isLogin ? _handleLogin : _handleRegister),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        _isLogin ? 'Login' : 'Register',
                        style: const TextStyle(fontSize: 18),
                      ),
              ),
              const SizedBox(height: 24),
              
              // Toggle Login/Register
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isLogin ? "Don't have an account?" : "Already have an account?",
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _isLogin = !_isLogin);
                    },
                    child: Text(
                      _isLogin ? 'Register' : 'Login',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// PART 4: COMMON ERROR CODES REFERENCE
// ============================================================================

/*
SIGN UP ERRORS:

┌─────────────────────────────┬──────────────────────────────────────────────┐
│ Error Code                  │ Description                                  │
├─────────────────────────────┼──────────────────────────────────────────────┤
│ weak-password               │ Password < 6 characters                      │
│ email-already-in-use        │ Email already registered                     │
│ invalid-email               │ Not a valid email format                     │
│ operation-not-allowed       │ Email/Password auth not enabled in Firebase  │
│ user-disabled               │ Account has been disabled                    │
│ too-many-requests           │ Rate limited - try again later               │
└─────────────────────────────┴──────────────────────────────────────────────┘

SIGN IN ERRORS:

┌─────────────────────────────┬──────────────────────────────────────────────┐
│ Error Code                  │ Description                                  │
├─────────────────────────────┼──────────────────────────────────────────────┤
│ user-not-found              │ No account with this email                   │
│ wrong-password              │ Incorrect password                           │
│ invalid-email               │ Not a valid email format                     │
│ user-disabled               │ Account has been disabled                    │
│ too-many-requests           │ Rate limited - try again later               │
└─────────────────────────────┴──────────────────────────────────────────────┘
*/

// ============================================================================
// PART 5: QUICK TEST FUNCTION
// ============================================================================

/*
// Run this to test Firebase Auth directly
Future<void> testFirebaseAuth() async {
  try {
    UserCredential userCredential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(
      email: 'test@example.com',
      password: 'test123456',
    );

    print('✅ Test successful!');
    print('User UID: ${userCredential.user!.uid}');
    print('Email: ${userCredential.user!.email}');
  } on FirebaseAuthException catch (e) {
    print('❌ Test failed: ${e.code} - ${e.message}');
  }
}
*/
