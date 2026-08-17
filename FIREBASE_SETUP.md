# Flutter E-Commerce App with Firebase CRUD

A modern Flutter e-commerce application with full CRUD operations using Firebase (Authentication, Firestore).

## Features

### 🔐 Authentication (Login/Register)
- Login with Phone Number/Username and Password
- Register new account
- Firebase Authentication integration
- Clean Red & White themed UI

### 📝 Create (Checkout/Address Entry)
- Checkout screen with address form
- Fields: Name, Province, District, Village, Phone Number
- Save orders to Firestore `orders` collection
- Real-time data synchronization

### 📖 Read (Order Status - Real-time)
- View order details (Order ID, Date, Product Name, Status)
- Real-time updates from Firestore
- Order status timeline (Processing → Shipping → Delivered)
- Clean, modern UI with icons

### ✏️ Update (Edit Address)
- Edit shipping address before order is processed
- Only available for orders with "Processing" status
- Update Firestore document in real-time

### ❌ Delete (Cancel Order)
- Cancel/delete orders
- Available for "Processing" and "Shipping" statuses
- Confirmation dialog before deletion

## Design
- **Color Scheme**: Red (#E53935) and White
- **Icons**: User, Map, Home, Phone for address fields
- **Theme**: Modern, clean, Material Design 3

## Firebase Setup

### Step 1: Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project"
3. Enter project name and follow the setup wizard

### Step 2: Register Your App

#### For Android:
1. Click "Add App" → Android
2. Enter your Android package name: `com.example.ecommerce_lao`
3. Download `google-services.json`
4. Place it in: `ecommerce_lao/android/app/google-services.json`

#### For iOS:
1. Click "Add App" → iOS
2. Enter your iOS bundle ID: `com.example.ecommerceLao`
3. Download `GoogleService-Info.plist`
4. Place it in: `ecommerce_lao/ios/Runner/GoogleService-Info.plist`

#### For Web:
1. Click "Add App" → Web
2. Register the app
3. Copy the Firebase config object

### Step 3: Update Firebase Configuration

Open `lib/config/firebase_options.dart` and replace the placeholder values with your actual Firebase project credentials:

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'YOUR_ACTUAL_WEB_API_KEY',
  appId: '1:YOUR_ACTUAL_APP_ID:web:YOUR_WEB_APP_ID',
  messagingSenderId: 'YOUR_ACTUAL_SENDER_ID',
  projectId: 'YOUR_PROJECT_ID',
  authDomain: 'YOUR_PROJECT_ID.firebaseapp.com',
  storageBucket: 'YOUR_PROJECT_ID.appspot.com',
);

static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_ACTUAL_ANDROID_API_KEY',
  appId: '1:YOUR_ACTUAL_APP_ID:android:YOUR_ANDROID_APP_ID',
  messagingSenderId: 'YOUR_ACTUAL_SENDER_ID',
  projectId: 'YOUR_PROJECT_ID',
  storageBucket: 'YOUR_PROJECT_ID.appspot.com',
);
```

**Alternative**: Run the FlutterFire CLI to automatically generate the configuration:
```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

### Step 4: Enable Firebase Services

#### Enable Authentication:
1. Go to Firebase Console → Authentication
2. Click "Get Started"
3. Enable "Email/Password" sign-in method
   - Note: Users will login using phone number as email (format: `phonenumber@temp.local`)

#### Enable Firestore Database:
1. Go to Firebase Console → Firestore Database
2. Click "Create Database"
3. Start in **Test Mode** (for development)
4. Choose a location close to your users

### Step 5: Firestore Security Rules

For production, update your Firestore rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Orders: users can read/write their own orders
    match /orders/{orderId} {
      allow read: if request.auth != null && 
                     resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && 
                       request.resource.data.userId == request.auth.uid;
      allow update, delete: if request.auth != null && 
                               resource.data.userId == request.auth.uid;
    }
  }
}
```

## Installation

1. **Clone or download** this project

2. **Install dependencies**:
   ```bash
   cd ecommerce_lao
   flutter pub get
   ```

3. **Configure Firebase** (see steps above)

4. **Run the app**:
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── config/
│   ├── firebase_init.dart       # Firebase initialization
│   └── firebase_options.dart    # Firebase configuration
├── models/
│   ├── address.dart             # Address model
│   ├── order.dart               # Order model with OrderItem
│   ├── product.dart             # Product model
│   └── user.dart                # User model
├── providers/
│   └── shop_provider.dart       # State management (Provider)
├── screens/
│   ├── login_screen.dart        # Login/Register screen
│   ├── home_screen.dart         # Home/Product listing
│   ├── cart_screen.dart         # Checkout/Address form
│   ├── order_status_screen.dart # Order status with CRUD
│   └── edit_order_screen.dart   # Edit order address
├── services/
│   └── firebase_service.dart    # Firebase CRUD operations
├── theme/
│   └── app_theme.dart           # App theme & colors
└── main.dart                    # App entry point
```

## Firestore Collections

### `users`
```javascript
{
  username: string,
  phoneNumber: string,
  email: null,
  createdAt: timestamp
}
```

### `orders`
```javascript
{
  userId: string,
  items: [
    {
      productId: string,
      productName: string,
      productImage: string,
      quantity: number,
      price: number
    }
  ],
  address: {
    name: string,
    province: string,
    city: string,
    village: string,
    phoneNumber: string
  },
  status: string, // 'processing', 'shipping', 'delivered', 'cancelled'
  createdAt: timestamp,
  updatedAt: timestamp,
  totalPrice: number
}
```

## CRUD Operations

| Operation | Screen | Firebase Method | Description |
|-----------|--------|-----------------|-------------|
| **Create** | Checkout | `firebaseService.createOrder()` | Save new order to Firestore |
| **Read** | Order Status | `firebaseService.getOrdersStream()` | Real-time order updates |
| **Update** | Edit Order | `firebaseService.updateOrderAddress()` | Update shipping address |
| **Delete** | Order Status | `firebaseService.deleteOrder()` | Cancel/delete order |

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.1
  flutter_svg: ^2.0.9
  firebase_core: ^3.6.0
  firebase_auth: ^5.3.1
  cloud_firestore: ^5.4.4
```

## Testing

### Test Login:
1. Register a new account with phone number and password
2. Login with credentials

### Test Create Order:
1. Add products to cart
2. Go to checkout
3. Fill in address details
4. Confirm order

### Test Read Orders:
1. Navigate to order status screen
2. View real-time order updates

### Test Update Address:
1. Go to order status screen
2. Click "ແກ້ໄຂທີ່ຢູ່" (Edit Address)
3. Update address fields
4. Save changes

### Test Delete Order:
1. Go to order status screen
2. Click "ຍົກເລີກຄຳສັ່ງຊື້" (Cancel Order)
3. Confirm deletion

## Troubleshooting

### Firebase Initialization Error
- Ensure `firebase_options.dart` has correct credentials
- Check that `google-services.json` is in the correct location

### Authentication Error
- Verify Email/Password is enabled in Firebase Console
- Check user exists in Authentication panel

### Firestore Permission Error
- Ensure Firestore is created
- Check security rules allow read/write access

## License

This project is for educational purposes.
