import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../providers/shop_provider.dart';
import '../theme/app_theme.dart';
import '../models/address.dart';
import 'order_status_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _provinceController = TextEditingController();
  final _cityController = TextEditingController();
  final _villageController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _provinceController.dispose();
    _cityController.dispose();
    _villageController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _loadAddress() {
    final provider = context.read<ShopProvider>();
    final address = provider.shippingAddress;
    if (address.name.isNotEmpty) {
      _nameController.text = address.name;
      _provinceController.text = address.province;
      _cityController.text = address.city;
      _villageController.text = address.village;
      _phoneController.text = address.phoneNumber;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAddress());
  }

  void _confirmOrder() async {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<ShopProvider>();

      // Update shipping address
      provider.updateShippingAddress(
        Address(
          id: provider.shippingAddress.id,
          name: _nameController.text,
          province: _provinceController.text,
          city: _cityController.text,
          village: _villageController.text,
          phoneNumber: _phoneController.text,
        ),
      );

      // Place order with Firebase
      final success = await provider.placeOrder();

      if (success && mounted) {
        // Show success dialog
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 28),
                  SizedBox(width: 8),
                  Text(
                    'ສ້າງຄຳສັ່ງຊື້ສຳເລັດ',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: const Text(
                'ຄຳສັ່ງຊື້ຂອງທ່ານຖືກສ້າງແລ້ວ!\nເຮົາຈະແຈ້ງໃຫ້ຊາບເມື່ອຄຳສັ່ງຊື້ຖືກດຳເນີນການ.',
                style: TextStyle(fontSize: 14),
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const OrderStatusScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'ຕົກລົງ',
                    style: TextStyle(color: AppColors.white),
                  ),
                ),
              ],
            );
          },
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'ບໍ່ສາມາດສ້າງຄຳສັ່ງຊື້ໄດ້'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final cartItems = provider.cartItems;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text(
          AppStrings.checkout,
          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: cartItems.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: AppColors.primary,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'ບໍ່ມີສິນຄ້າໃນກະຕ່າ',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Cart Items
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.shopping_bag_outlined,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                AppStrings.orderSummary,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ...cartItems.map((item) => _buildCartItem(item)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Address Form
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.location_on_outlined,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                AppStrings.shippingAddress,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Name
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: AppStrings.fullName,
                              prefixIcon: Icon(Icons.person_outline, color: AppColors.primary),
                              hintText: 'ໃສ່ຊື່ ແລະ ນາມສະກຸນ',
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'ກະລຸນາໃສ່ຊື່';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          // Province
                          TextFormField(
                            controller: _provinceController,
                            decoration: const InputDecoration(
                              labelText: AppStrings.province,
                              prefixIcon: Icon(Icons.location_city, color: AppColors.primary),
                              hintText: 'ໃສ່ແຂວງ',
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'ກະລຸນາໃສ່ແຂວງ';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          // City/District
                          TextFormField(
                            controller: _cityController,
                            decoration: const InputDecoration(
                              labelText: AppStrings.city,
                              prefixIcon: Icon(Icons.map_outlined, color: AppColors.primary),
                              hintText: 'ໃສ່ເມືອງ',
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'ກະລຸນາໃສ່ເມືອງ';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          // Village
                          TextFormField(
                            controller: _villageController,
                            decoration: const InputDecoration(
                              labelText: AppStrings.village,
                              prefixIcon: Icon(Icons.home_outlined, color: AppColors.primary),
                              hintText: 'ໃສ່ບ້ານ',
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'ກະລຸນາໃສ່ບ້ານ';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          // Phone
                          TextFormField(
                            controller: _phoneController,
                            decoration: const InputDecoration(
                              labelText: AppStrings.phoneNumber,
                              prefixIcon: Icon(Icons.phone_outlined, color: AppColors.primary),
                              hintText: 'ໃສ່ເບີໂທລະສັບ',
                            ),
                            keyboardType: TextInputType.phone,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'ກະລຸນາໃສ່ເບີໂທ';
                              }
                              if (value.length < 9) {
                                return 'ເບີໂທຕ້ອງມີຢ່າງໜ້ອຍ 9 ຕົວເລກ';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
      bottomSheet: cartItems.isNotEmpty
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Total Price
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          AppStrings.totalPrice,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${provider.cartTotal.toStringAsFixed(0)} ${AppStrings.kip}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Confirm Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: provider.isLoading ? null : _confirmOrder,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                          shadowColor: AppColors.primary.withOpacity(0.4),
                        ),
                        child: provider.isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                                ),
                              )
                            : const Text(
                                AppStrings.confirmOrder,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildCartItem(dynamic item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Product Thumbnail
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SvgPicture.asset(
                item.image,
                fit: BoxFit.contain,
                placeholderBuilder: (context) => const Center(
                  child: CircularProgressIndicator(),
                ),
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.shopping_bag,
                    size: 40,
                    color: AppColors.grey,
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.price.toStringAsFixed(0)} ${AppStrings.kip}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                // Quantity Controls
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.remove, size: 18, color: AppColors.primary),
                        onPressed: () {
                          context.read<ShopProvider>().updateCartItemQuantity(
                                item.id,
                                item.quantity - 1,
                              );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.quantity.toString(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.add, size: 18, color: AppColors.primary),
                        onPressed: () {
                          context.read<ShopProvider>().updateCartItemQuantity(
                                item.id,
                                item.quantity + 1,
                              );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Delete Button
          Container(
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () {
                context.read<ShopProvider>().removeFromCart(item.id);
              },
            ),
          ),
        ],
      ),
    );
  }
}
