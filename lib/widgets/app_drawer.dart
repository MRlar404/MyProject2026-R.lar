import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shop_provider.dart';
import '../theme/app_theme.dart';
import '../screens/home_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/login_screen.dart';

// Import Randa Store Screen (we'll create it next)
import '../screens/randa_store_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final randaUser = provider.randaUser;
    
    // Fallback if randaUser is null
    final userName = randaUser?['name'] ?? 'User';
    final userEmail = randaUser?['email'] ?? 'user@email.com';
    final userId = randaUser?['user_id'] ?? '0001';

    return Drawer(
      child: Column(
        children: [
          // User Profile Header
          UserAccountsDrawerHeader(
            accountName: Text(
              userName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            accountEmail: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(userEmail),
                Text('ID: $userId', style: const TextStyle(fontSize: 12)),
              ],
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: AppColors.white,
              child: Text(
                userName[0].toUpperCase(),
                style: const TextStyle(fontSize: 32, color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ),
            decoration: const BoxDecoration(
              color: AppColors.primary,
            ),
          ),
          
          // Navigation Links
          ListTile(
            leading: const Icon(Icons.home, color: AppColors.primary),
            title: const Text('Home'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
              );
            },
          ),
          
          ListTile(
            leading: const Icon(Icons.store, color: AppColors.primary),
            title: const Text('Randa Store (ร้านด้า)'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const RandaStoreScreen()),
              );
            },
          ),
          
          ListTile(
            leading: const Icon(Icons.shopping_cart, color: AppColors.primary),
            title: const Text('Shopping Cart (ตะกร้าสินค้า)'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartScreen()),
              );
            },
          ),
          
          const Divider(),
          
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text('Logout'),
            onTap: () {
              provider.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
