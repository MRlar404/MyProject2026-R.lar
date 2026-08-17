import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFFE53935);
  static const Color primaryLight = Color(0xFFFFCDD2);
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF5F5F5);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color greyLight = Color(0xFFE0E0E0);
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color blue = Color(0xFF1976D2);
  static const Color orange = Color(0xFFFF9800);
  static const Color green = Color(0xFF4CAF50);
  static const Color white = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFD32F2F);
}

class AppStrings {
  // General
  static const String appName = 'Shop';
  static const String kip = 'Kip';
  
  // Login/Signup
  static const String username = 'ຊື່ຜູ້ໃຊ້ / ເບີໂທ';
  static const String password = 'ລະຫັດຜ່ານ';
  static const String register = 'ສະໝັກບັນຊີ';
  static const String login = 'ເຂົ້າສູ່ລະບົບ';
  static const String forgotPassword = 'ລືມລະຫັດຜ່ານ?';
  static const String dontHaveAccount = 'ຍັງບໍ່ມີບັນຊີ? ';
  static const String alreadyHaveAccount = 'ມີບັນຊີແລ້ວ? ';
  
  // Home
  static const String search = 'ຄົ້ນຫາສິນຄ້າ...';
  static const String shop = 'ຮ້ານຄ້າ';
  static const String cart = 'ກະຕ່າ';
  static const String profile = 'ໂປຣໄຟລ໌';
  
  // Product Detail
  static const String addToCart = 'ເພີ່ມລົງກະຕ່າ';
  static const String productDetail = 'ລາຍລະອຽດສິນຄ້າ';
  
  // Checkout
  static const String checkout = 'ຊຳລະເງິນ';
  static const String orderSummary = 'ສະຫຼຸບຄຳສັ່ງຊື້';
  static const String totalPrice = 'ລາຄາລວມທັງໝົດ';
  static const String confirmOrder = 'ຢືນຢັນຄຳສັ່ງຊື້';
  static const String confirm = 'ຢືນຢັນ';
  
  // Address Form
  static const String fullName = 'ຊື່ ແລະ ນາມສະກຸນ';
  static const String province = 'ແຂວງ';
  static const String city = 'ເມືອງ';
  static const String village = 'ບ້ານ';
  static const String phoneNumber = 'ເບີໂທລະສັບ';
  static const String shippingAddress = 'ທີ່ຢູ່ຈັດສົ່ງ';
  static const String addShippingAddress = 'ເພີ່ມທີ່ຢູ່ຈັດສົ່ງ';
  
  // Order Status
  static const String orderStatus = 'ສະຖານະການຈັດສົ່ງ';
  static const String shippingStatus = 'ສະຖານະການຈັດສົ່ງ';
  static const String orderHistory = 'ປະຫວັດຄຳສັ່ງຊື້';
  static const String processing = 'ກຳລັງດຳເນີນການ';
  static const String shipping = 'ກຳລັງຈັດສົ່ງ';
  static const String delivered = 'ຈັດສົ່ງແລ້ວ';
  static const String cancelled = 'ຍົກເລີກແລ້ວ';
  
  // Profile
  static const String userId = 'ID: ';
  static const String logout = 'ອອກຈາກລະບົບ';
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primary,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.primaryLight,
        surface: AppColors.surface,
        background: AppColors.background,
        error: AppColors.error,
        onPrimary: AppColors.white,
        onSecondary: AppColors.textPrimary,
        onSurface: AppColors.textPrimary,
        onBackground: AppColors.textPrimary,
        onError: AppColors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: const TextStyle(color: AppColors.grey),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: AppColors.white,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.grey,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }
}
