# Firebase Authentication Debugging Guide

## Problem: User Registration Not Appearing in Firebase Console

This guide explains why users might not appear in the Firebase Authentication console and how to fix it.

---

## Common Causes & Solutions

### 1. **Email/Password Authentication Not Enabled in Firebase Console**

**Problem:** The most common reason for registration failure.

**Solution:**
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Navigate to **Authentication** → **Sign-in method**
4. Enable **Email/Password** sign-in method
5. Click **Save**

---

### 2. **Using Phone Number as Email (Incorrect Format)**

**Problem:** Your app was using phone numbers as email addresses (e.g., `0201234567` instead of `user@example.com`).

**Why it fails:**
- Firebase Auth requires valid email format for email/password authentication
- Invalid email formats are silently rejected or cause errors

**Solution:** Use proper email format:
```dart
// ✅ Correct
await authService.signUp('user@example.com', 'password123');

// ❌ Wrong (will fail)
await authService.signUp('0201234567', 'password123');
```

---

### 3. **Weak Password Policy**

**Problem:** Password is too simple.

**Firebase Requirements:**
- Minimum 6 characters
- Mix of letters and numbers recommended

**Error Code:** `weak-password`

**Debug Output:**
```
❌ FirebaseAuthException during sign up:
   Error Code: weak-password
   Error Message: The password provided is too weak.
⚠️ The password provided is too weak.
```

**Solution:** Use stronger passwords (6+ characters)

---

### 4. **Email Already in Use**

**Problem:** Trying to register with an existing email.

**Error Code:** `email-already-in-use`

**Debug Output:**
```
❌ FirebaseAuthException during sign up:
   Error Code: email-already-in-use
   Error Message: The email address is already in use.
⚠️ An account already exists for that email.
```

**Solution:** 
- Use a different email
- Or delete the existing user from Firebase Console first

---

### 5. **Firebase Not Properly Initialized**

**Problem:** `Firebase.initializeApp()` not called before auth operations.

**Solution:** Ensure proper initialization in `main.dart`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}
```

---

### 6. **Missing Internet Permission (Android)**

**Problem:** App cannot connect to Firebase servers.

**Solution:** Check `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
```

---

### 7. **Wrong Firebase Project Configuration**

**Problem:** App is connected to a different Firebase project.

**Solution:**
1. Check `firebase_options.dart` matches your project
2. Verify `google-services.json` (Android) or `GoogleService-Info.plist` (iOS)
3. Re-download config files from Firebase Console if needed

---

## Debug Console Output Examples

### Successful Registration
```
✅ User registered successfully: user@example.com
📝 User UID: abc123xyz456
✅ Registration successful!
   User ID: abc123xyz456
   Email: user@example.com
   Check Firebase Console: https://console.firebase.google.com/
```

### Failed Registration - Weak Password
```
❌ FirebaseAuthException during sign up:
   Error Code: weak-password
   Error Message: The password provided is too weak.
⚠️ The password provided is too weak.
```

### Failed Registration - Email Already Used
```
❌ FirebaseAuthException during sign up:
   Error Code: email-already-in-use
   Error Message: The email address is already in use.
⚠️ An account already exists for that email.
```

### Failed Login - Wrong Password
```
❌ FirebaseAuthException during sign in:
   Error Code: wrong-password
   Error Message: The password is invalid.
⚠️ Wrong password provided for that user.
```

### Failed Login - User Not Found
```
❌ FirebaseAuthException during sign in:
   Error Code: user-not-found
   Error Message: There is no user record corresponding to this identifier.
⚠️ No user found for that email.
```

---

## How to Verify User Registration

### Step 1: Check Firebase Console
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Navigate to **Authentication** → **Users**
4. You should see the registered user with:
   - Email
   - UID
   - Creation time
   - Sign-in provider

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

## Testing Checklist

- [ ] Firebase project created
- [ ] Email/Password authentication enabled in Firebase Console
- [ ] `firebase_core` and `firebase_auth` packages installed
- [ ] `Firebase.initializeApp()` called in `main.dart`
- [ ] Platform configuration files added (`google-services.json` / `GoogleService-Info.plist`)
- [ ] Internet permission granted in AndroidManifest.xml
- [ ] Using valid email format (not phone numbers)
- [ ] Password is at least 6 characters
- [ ] Debug console shows no errors

---

## Quick Test Code

Test registration directly:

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

## Contact & Resources

- [Firebase Auth Documentation](https://firebase.google.com/docs/auth)
- [Firebase Auth Error Codes](https://firebase.google.com/docs/reference/js/auth#error_codes)
- [Flutter Firebase Setup](https://firebase.flutter.dev/docs/overview)
