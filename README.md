# Lao E-Commerce Mobile Application

A modern e-commerce mobile application built with Flutter, featuring Lao language support and Material Design.

## Features

### 🛍️ General Features
- **Lao Language Interface**: Full Lao language support throughout the app
- **Material Design**: Clean, modern UI following Material Design 3 guidelines
- **State Management**: Using Provider for efficient state management
- **Responsive Design**: Adapts to different screen sizes

### 📱 Screens Implemented

#### 1. Login / Sign Up Screen
- Blue shop icon logo
- Username/Phone number and Password input fields with clear buttons
- Register button (ສະໝັກບັນຊີ)
- Forgot Password link
- Toggle between Login and Register modes

#### 2. Home / Shop Product Grid
- Search bar with shop title
- Product cards displaying:
  - Product image (SVG format)
  - Product title (e.g., Pepsi, Beerlao)
  - Price in Kip
  - Checkbox for selection
- Bottom navigation with 3 tabs: Shop, Cart, Profile

#### 3. Product Detail Screen
- Large product image
- Clear price display in Kip
- Quantity selector with Plus/Minus buttons
- "Add to Cart" button (ເພີ່ມລົງກະຕ່າ)

#### 4. Checkout / Order Summary
- Item list with thumbnails and calculated prices
- Address form with fields:
  - Name (ຊື່ ແລະ ນາມສະກຸນ)
  - Province (ແຂວງ)
  - City (ເມືອງ)
  - Village (ບ້ານ)
  - Phone Number (ເບີໂທລະສັບ)
- Total price bar (ລາຄາລວມທັງໝົດ)
- Confirm Order button

#### 5. Order Status / Tracking
- Status indicators with colored dots:
  - Blue: Processing (ກຳລັງດຳເນີນການ)
  - Orange: Shipping (ກຳລັງຈັດສົ່ງ)
  - Green: Delivered (ຈັດສົ່ງແລ້ວ)
- Order summary with item details
- Shipping address display

#### 6. User Profile Screen
- Circular profile picture
- User info (Name/Email/ID)
- Menu options:
  - Order History (ປະຫວັດຄຳສັ່ງຊື້)
  - Shipping Address (ເພີ່ມທີ່ຢູ່ຈັດສົ່ງ)
- Logout functionality

## Project Structure

```
ecommerce_lao/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── models/                   # Data models
│   │   ├── product.dart
│   │   ├── user.dart
│   │   ├── address.dart
│   │   ├── order.dart
│   │   └── models.dart
│   ├── screens/                  # UI screens
│   │   ├── login_screen.dart
│   │   ├── home_screen.dart
│   │   ├── product_detail_screen.dart
│   │   ├── cart_screen.dart
│   │   ├── order_status_screen.dart
│   │   └── profile_screen.dart
│   ├── providers/                # State management
│   │   └── shop_provider.dart
│   ├── theme/                    # Theme and constants
│   │   ├── app_theme.dart
│   │   └── constants.dart
│   └── utils/                    # Utilities
├── assets/
│   └── images/                   # SVG product images
└── pubspec.yaml
```

## Getting Started

### Prerequisites
- Flutter SDK (latest stable version)
- Dart SDK
- Android Studio / VS Code
- Android Emulator or iOS Simulator

### Installation

1. Clone or navigate to the project directory:
```bash
cd ecommerce_lao
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

### Building for Production

#### Android APK
```bash
flutter build apk --release
```

#### iOS
```bash
flutter build ios --release
```

## Dependencies

- **provider**: ^6.1.1 - State management
- **flutter_svg**: ^2.0.9 - SVG image support
- **cupertino_icons**: ^1.0.8 - iOS-style icons

## Lao Language Strings

Key Lao translations used in the app:

| English | Lao |
|---------|-----|
| Username | ຊື່ຜູ້ໃຊ້ / ເບີໂທ |
| Password | ລະຫັດຜ່ານ |
| Register | ສະໝັກບັນຊີ |
| Login | ເຂົ້າສູ່ລະບົບ |
| Total Price | ລາຄາລວມທັງໝົດ |
| Add to Cart | ເພີ່ມລົງກະຕ່າ |
| Order Status | ສະຖານະການຈັດສົ່ງ |
| Confirm | ຢືນຢັນ |
| Province | ແຂວງ |
| City | ເມືອງ |
| Village | ບ້ານ |

## Sample Products

The app comes with pre-loaded sample products:
- Pepsi (15,000 Kip)
- Beerlao (25,000 Kip)
- Coca Cola (15,000 Kip)
- Sprite (15,000 Kip)
- Red Bull (20,000 Kip)
- Water (5,000 Kip)

## Customization

### Adding New Products
Edit `lib/providers/shop_provider.dart` and add new Product instances to the `_products` list.

### Changing Theme Colors
Modify `lib/theme/app_theme.dart` to customize colors and styling.

### Adding New Languages
The app structure supports easy localization. Add new language strings to `AppStrings` class.

## License

This project is created for demonstration purposes.

## Support

For questions or issues, please contact the development team.
