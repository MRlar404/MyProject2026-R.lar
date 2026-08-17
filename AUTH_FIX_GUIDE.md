# Firebase Authentication Fix Guide

## Problem: User Registration Not Appearing in Firebase Console

This guide provides the complete solution for Firebase Authentication issues in your Flutter app.

---

## ✅ Quick Checklist

Before testing, verify these items:

- [ ] **Email/Password authentication enabled** in Firebase Console
- [ ] **Valid email format** (e.g., `user@example.com`, NOT phone numbers)
- [ ] **Password at least 6 characters**
- [ ] **Internet connection** available
- [ ] **Firebase initialized** in `main.dart`

---

## 🔧 Step 1: Enable Email/Password in Firebase Console

This is the **MOST COMMON** reason for registration failures!

### Instructions:

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Click **Authentication** in the left sidebar
4. Click **Sign-in method** tab
5. Find **Email/Password** in the list
6. Click on it and **Enable** it
7. Click **Save**

![Enable Email/Password](https://firebase.google.com/images/support/signin-methods-email.png)

---

## 📱 Step 2: Correct main.dart Initialization

Your current `main.dart` is already correct! Here's the verified setup:

```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  // ✅ IMPORTANT: Ensure binding is initialized before Firebase
  WidgetsFlutterBinding.ensureInitialized();
  
  // ✅ Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(MyApp());
}
```

**Your current setup in `lib/config/firebase_init.dart` is correct!** ✅

---

## 🔐 Step 3: AuthService Class with Error Handling

Your `lib/services/auth_service.dart` already has excellent error handling! Here's a summary:

### signUp(String email, String password)

```dart
Future<User?> signUp(String email, String password) async {
  try {
    UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    User? user = userCredential.user;

    if (user != null) {
      // Save user data to Firestore
      await _firestore.collection('users').doc(user.uid).set({
        'email': email,
        'phoneNumber': email,
        'username': email.split('@').first,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ User registered successfully: ${user.email}');
      print('📝 User UID: ${user.uid}');
      return user;
    }

    return null;
  } on FirebaseAuthException catch (e) {
    print('❌ FirebaseAuthException during sign up:');
    print('   Error Code: ${e.code}');
    print('   Error Message: ${e.message}');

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
      default:
        print('⚠️ Unknown error occurred.');
    }

    rethrow;
  }
}
```

### signIn(String email, String password)

```dart
Future<User?> signIn(String email, String password) async {
  try {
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
    print('❌ FirebaseAuthException during sign in:');
    print('   Error Code: ${e.code}');
    print('   Error Message: ${e.message}');

    switch (e.code) {
      case 'user-not-found':
        print('⚠️ No user found for that email.');
        break;
      case 'wrong-password':
        print('⚠️ Wrong password provided for that user.');
        break;
      default:
        print('⚠️ Unknown error occurred.');
    }

    rethrow;
  }
}
```

---

## 🎨 Step 4: UI Integration with TextEditingController

Your `login_screen.dart` already uses `TextEditingController` correctly! Here's how it's called:

### Login Button

```dart
void _handleLogin() async {
  if (_formKey.currentState!.validate()) {
    final provider = context.read<ShopProvider>();
    final success = await provider.login(
      _usernameController.text,  // Email from TextEditingController
      _passwordController.text,   // Password from TextEditingController
    );

    if (success && mounted) {
      print('✅ Login successful!');
      print('   User ID: ${provider.currentUser!.id}');
      print('   Email: ${provider.currentUser!.email}');
      
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }
}
```

### Register Button

```dart
void _handleRegister() async {
  if (_formKey.currentState!.validate()) {
    // Validate email format
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(_usernameController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ກະລຸນາໃສ່ອີເມວໃຫ້ຖືກຕ້ອງ')),
      );
      return;
    }

    final provider = context.read<ShopProvider>();
    final success = await provider.register(
      _usernameController.text,  // Email
      _usernameController.text,  // Phone (using email)
      _passwordController.text,  // Password
    );

    if (success && mounted) {
      print('✅ Registration successful!');
      print('   User ID: ${provider.currentUser!.id}');
      print('   Email: ${provider.currentUser!.email}');
      print('   Check Firebase Console: https://console.firebase.google.com/');
      
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }
}
```

---

## 🐛 Debugging Tips: Why Users Don't Show in Firebase Console

### 1. **Email/Password Authentication Not Enabled** ⚠️

**Most Common Issue!**

- **Symptom:** App doesn't crash, but registration silently fails
- **Error Code:** `operation-not-allowed`
- **Solution:** Enable Email/Password in Firebase Console (see Step 1)

### 2. **Invalid Email Format**

**Problem:** Using phone numbers like `0201234567` instead of emails

```dart
// ❌ WRONG - Will fail
await authService.signUp('0201234567', 'password123');

// ✅ CORRECT - Must be valid email format
await authService.signUp('user@example.com', 'password123');
```

**Why it fails:**
- Firebase Auth requires valid email format for email/password authentication
- Invalid formats are rejected with `invalid-email` error

### 3. **Weak Password**

**Error Code:** `weak-password`

**Debug Output:**
```
❌ FirebaseAuthException during sign up:
   Error Code: weak-password
   Error Message: The password provided is too weak.
⚠️ The password provided is too weak.
```

**Solution:** Use passwords with at least 6 characters

### 4. **Email Already in Use**

**Error Code:** `email-already-in-use`

**Debug Output:**
```
❌ FirebaseAuthException during sign up:
   Error Code: email-already-in-use
   Error Message: The email address is already in use.
⚠️ An account already exists for that email.
```

**Solution:** Use a different email or delete existing user from Firebase Console

### 5. **Firebase Not Initialized**

**Symptom:** App crashes with "Firebase not initialized" error

**Solution:** Your `main.dart` already has correct initialization ✅

### 6. **Missing Internet Permission (Android)**

Check `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
```

### 7. **Wrong Firebase Project**

**Symptom:** Users appear in wrong Firebase project

**Solution:**
- Verify `firebase_options.dart` matches your project
- Re-download `google-services.json` from Firebase Console if needed

---

## 📊 Debug Console Output Examples

### ✅ Successful Registration

```
✅ User registered successfully: test@example.com
📝 User UID: abc123xyz456
✅ Registration successful!
   User ID: abc123xyz456
   Email: test@example.com
   Check Firebase Console: https://console.firebase.google.com/
```

### ❌ Failed Registration - Weak Password

```
❌ FirebaseAuthException during sign up:
   Error Code: weak-password
   Error Message: The password provided is too weak.
⚠️ The password provided is too weak.
```

### ❌ Failed Registration - Email Already Used

```
❌ FirebaseAuthException during sign up:
   Error Code: email-already-in-use
   Error Message: The email address is already in use.
⚠️ An account already exists for that email.
```

### ❌ Failed Registration - Auth Not Enabled

```
❌ FirebaseAuthException during sign up:
   Error Code: operation-not-allowed
   Error Message: The given sign-in provider is disabled for this Firebase project.
⚠️ Email/password accounts are not enabled.
```

### ❌ Failed Login - Wrong Password

```
❌ FirebaseAuthException during sign in:
   Error Code: wrong-password
   Error Message: The password is invalid.
⚠️ Wrong password provided for that user.
```

### ❌ Failed Login - User Not Found

```
❌ FirebaseAuthException during sign in:
   Error Code: user-not-found
   Error Message: There is no user record corresponding to this identifier.
⚠️ No user found for that email.
```

---

## ✅ How to Verify User Registration

### Step 1: Check Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Navigate to **Authentication** → **Users**
4. You should see the registered user with:
   - Email
   - UID
   - Creation time
   - Sign-in provider (Email/Password)

### Step 2: Check Firestore Database

1. Go to **Firestore Database** in Firebase Console
2. Check `users` collection
3. Find document with user's UID
4. Verify user data is stored correctly

### Step 3: Check Debug Console

Look for success messages:
```
✅ User registered successfully: user@example.com
📝 User UID: abc123xyz456
```

---

## 🧪 Testing Checklist

Use this checklist when testing:

- [ ] Firebase project created
- [ ] Email/Password authentication **enabled** in Firebase Console
- [ ] `firebase_core` and `firebase_auth` packages installed
- [ ] `Firebase.initializeApp()` called in `main.dart`
- [ ] Platform configuration files added (`google-services.json` / `GoogleService-Info.plist`)
- [ ] Internet permission granted in AndroidManifest.xml
- [ ] Using **valid email format** (not phone numbers)
- [ ] Password is at least 6 characters
- [ ] Debug console shows no errors
- [ ] User appears in Firebase Console → Authentication → Users

---

## 🧪 Quick Test Code

Test registration directly in your code:

```dart
import 'package:firebase_auth/firebase_auth.dart';

Future<void> testRegistration() async {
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
```

---

## 📋 Error Code Reference

| Error Code | Description | Solution |
|------------|-------------|----------|
| `weak-password` | Password too simple | Use 6+ characters |
| `email-already-in-use` | Email registered | Use different email |
| `invalid-email` | Bad email format | Use valid email (e.g., `user@example.com`) |
| `operation-not-allowed` | Email/Password not enabled | Enable in Firebase Console |
| `user-not-found` | No account with email | Register first |
| `wrong-password` | Incorrect password | Reset password or try again |
| `user-disabled` | Account disabled | Contact support |
| `too-many-requests` | Rate limited | Wait and try again |

---

## 🔗 Resources

- [Firebase Auth Documentation](https://firebase.google.com/docs/auth)
- [Firebase Auth Error Codes](https://firebase.google.com/docs/reference/js/auth#error_codes)
- [Flutter Firebase Setup](https://firebase.flutter.dev/docs/overview)
- [Firebase Console](https://console.firebase.google.com/)

---

## 🎯 Summary

Your code is already well-structured! The most likely issue is:

1. **Email/Password authentication not enabled** in Firebase Console
2. **Using phone numbers instead of valid email format**

**To fix:**
1. Enable Email/Password in Firebase Console
2. Use valid email format (e.g., `user@example.com`)
3. Check debug console for specific error codes
4. Verify user appears in Firebase Console → Authentication → Users
