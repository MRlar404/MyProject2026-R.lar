import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Test screen for Firebase Authentication
/// Use this to quickly test registration and login without going through the full UI
/// 
/// HOW TO USE:
/// 1. Temporarily replace home in main.dart with: home: FirebaseAuthTestScreen()
/// 2. Run the app
/// 3. Check debug console for output
/// 4. Revert main.dart after testing
class FirebaseAuthTestScreen extends StatefulWidget {
  const FirebaseAuthTestScreen({super.key});

  @override
  State<FirebaseAuthTestScreen> createState() => _FirebaseAuthTestScreenState();
}

class _FirebaseAuthTestScreenState extends State<FirebaseAuthTestScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  
  String _output = '';
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _testSignUp() async {
    setState(() {
      _isLoading = true;
      _output = 'Testing registration...\n';
    });

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      if (email.isEmpty || password.isEmpty) {
        setState(() {
          _output = '❌ Please enter email and password';
          _isLoading = false;
        });
        return;
      }

      // Validate email format
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(email)) {
        setState(() {
          _output = '❌ Invalid email format. Use: user@example.com';
          _isLoading = false;
        });
        return;
      }

      print('🔵 Attempting to register: $email');
      
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;

      if (user != null) {
        // Save to Firestore
        await _firestore.collection('users').doc(user.uid).set({
          'email': email,
          'phoneNumber': email,
          'username': email.split('@').first,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        print('✅ User registered successfully: ${user.email}');
        print('📝 User UID: ${user.uid}');
        print('🔗 Check Firebase Console: https://console.firebase.google.com/');

        setState(() {
          _output = '''
✅ Registration Successful!

Email: ${user.email}
UID: ${user.uid}

Check Firebase Console:
Authentication → Users

🔗 https://console.firebase.google.com/
''';
          _isLoading = false;
        });
      }
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException during sign up:');
      print('   Error Code: ${e.code}');
      print('   Error Message: ${e.message}');

      String errorMessage;
      switch (e.code) {
        case 'weak-password':
          errorMessage = '⚠️ Weak password (use 6+ characters)';
          break;
        case 'email-already-in-use':
          errorMessage = '⚠️ Email already registered';
          break;
        case 'invalid-email':
          errorMessage = '⚠️ Invalid email format';
          break;
        case 'operation-not-allowed':
          errorMessage = '⚠️ Email/Password not enabled in Firebase Console!';
          break;
        case 'user-disabled':
          errorMessage = '⚠️ Account disabled';
          break;
        case 'too-many-requests':
          errorMessage = '⚠️ Too many requests. Try again later.';
          break;
        default:
          errorMessage = '⚠️ Error: ${e.message}';
      }

      setState(() {
        _output = '''
❌ Registration Failed

Error Code: ${e.code}
Error Message: ${e.message}

$errorMessage

💡 Solutions:
1. Enable Email/Password in Firebase Console
2. Use valid email format (user@example.com)
3. Use stronger password (6+ characters)
''';
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Unexpected error: $e');
      setState(() {
        _output = '❌ Unexpected error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _testSignIn() async {
    setState(() {
      _isLoading = true;
      _output = 'Testing login...\n';
    });

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      if (email.isEmpty || password.isEmpty) {
        setState(() {
          _output = '❌ Please enter email and password';
          _isLoading = false;
        });
        return;
      }

      print('🔵 Attempting to login: $email');
      
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;

      if (user != null) {
        print('✅ User signed in successfully: ${user.email}');
        print('📝 User UID: ${user.uid}');

        setState(() {
          _output = '''
✅ Login Successful!

Email: ${user.email}
UID: ${user.uid}
Signed In: ${DateTime.now().toString()}
''';
          _isLoading = false;
        });
      }
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException during sign in:');
      print('   Error Code: ${e.code}');
      print('   Error Message: ${e.message}');

      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = '⚠️ No user found with this email';
          break;
        case 'wrong-password':
          errorMessage = '⚠️ Wrong password';
          break;
        case 'invalid-email':
          errorMessage = '⚠️ Invalid email format';
          break;
        case 'user-disabled':
          errorMessage = '⚠️ Account disabled';
          break;
        case 'too-many-requests':
          errorMessage = '⚠️ Too many requests. Try again later.';
          break;
        default:
          errorMessage = '⚠️ Error: ${e.message}';
      }

      setState(() {
        _output = '''
❌ Login Failed

Error Code: ${e.code}
Error Message: ${e.message}

$errorMessage
''';
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Unexpected error: $e');
      setState(() {
        _output = '❌ Unexpected error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _testDeleteUser() async {
    final user = _auth.currentUser;
    if (user == null) {
      setState(() {
        _output = '❌ No user currently signed in';
      });
      return;
    }

    try {
      await user.delete();
      print('✅ User deleted successfully');
      setState(() {
        _output = '✅ User deleted successfully\n\nYou can now re-register with the same email.';
      });
    } on FirebaseAuthException catch (e) {
      print('❌ Failed to delete user: ${e.code}');
      setState(() {
        _output = '❌ Failed to delete user: ${e.code}\n\nYou may need to re-authenticate before deleting.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Auth Test'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Card(
              color: Colors.blue,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  '🧪 Firebase Authentication Test',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Email Field
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
                hintText: 'test@example.com',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            
            // Password Field
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock),
                hintText: '••••••••',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            
            // Test Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _testSignUp,
                    icon: _isLoading ? const SizedBox.shrink() : const Icon(Icons.person_add),
                    label: Text(_isLoading ? 'Testing...' : 'Register'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _testSignIn,
                    icon: _isLoading ? const SizedBox.shrink() : const Icon(Icons.login),
                    label: Text(_isLoading ? 'Testing...' : 'Login'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Delete User Button
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _testDeleteUser,
              icon: const Icon(Icons.delete, color: Colors.red),
              label: const Text(
                'Delete Current User',
                style: TextStyle(color: Colors.red),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: Colors.red),
              ),
            ),
            const SizedBox(height: 24),
            
            // Output Display
            const Text(
              'Debug Output:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _output.isEmpty ? 'Run a test to see output...' : _output,
                style: const TextStyle(
                  color: Colors.greenAccent,
                  fontFamily: 'monospace',
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Instructions
            const Card(
              color: Colors.amber,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📋 How to Use:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '1. Enter a valid email (e.g., test@example.com)',
                      style: TextStyle(fontSize: 14),
                    ),
                    Text(
                      '2. Enter a password (6+ characters)',
                      style: TextStyle(fontSize: 14),
                    ),
                    Text(
                      '3. Click "Register" to create a new user',
                      style: TextStyle(fontSize: 14),
                    ),
                    Text(
                      '4. Check Firebase Console → Authentication → Users',
                      style: TextStyle(fontSize: 14),
                    ),
                    Text(
                      '5. Click "Login" to test signing in',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
