import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shop_provider.dart';
import '../theme/app_theme.dart';
import '../models/order.dart';
import '../models/address.dart';

class EditOrderScreen extends StatefulWidget {
  final Order order;

  const EditOrderScreen({super.key, required this.order});

  @override
  State<EditOrderScreen> createState() => _EditOrderScreenState();
}

class _EditOrderScreenState extends State<EditOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _provinceController;
  late TextEditingController _cityController;
  late TextEditingController _villageController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.order.address.name);
    _provinceController = TextEditingController(text: widget.order.address.province);
    _cityController = TextEditingController(text: widget.order.address.city);
    _villageController = TextEditingController(text: widget.order.address.village);
    _phoneController = TextEditingController(text: widget.order.address.phoneNumber);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _provinceController.dispose();
    _cityController.dispose();
    _villageController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _saveAddress() async {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<ShopProvider>();
      
      final updatedAddress = Address(
        id: widget.order.address.id,
        name: _nameController.text,
        province: _provinceController.text,
        city: _cityController.text,
        village: _villageController.text,
        phoneNumber: _phoneController.text,
      );

      final success = await provider.updateOrderAddress(widget.order.id, updatedAddress);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('ບັນທຶກທີ່ຢູ່ສຳເລັດ'),
              backgroundColor: AppColors.green,
            ),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(provider.errorMessage ?? 'ບໍ່ສາມາດບັນທຶກທີ່ຢູ່ໄດ້'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text(
          'ແກ້ໄຂທີ່ຢູ່ຈັດສົ່ງ',
          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.blue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.blue.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.info_outline,
                        color: AppColors.blue,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ຂໍ້ມູນຄຳສັ່ງຊື້',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ເລກຄຳສັ່ງ: #${widget.order.id.substring(0, 8)}...',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Form Header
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
                    'ທີ່ຢູ່ຈັດສົ່ງ',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Name Field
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
              const SizedBox(height: 16),
              // Province Field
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
              const SizedBox(height: 16),
              // City/District Field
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
              const SizedBox(height: 16),
              // Village Field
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
              const SizedBox(height: 16),
              // Phone Field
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
              const SizedBox(height: 32),
              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: provider.isLoading ? null : _saveAddress,
                  icon: provider.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    provider.isLoading ? 'ກຳລັງບັນທຶກ...' : 'ບັນທຶກການປ່ຽນແປງ',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                    shadowColor: AppColors.primary.withOpacity(0.4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Cancel Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_outlined),
                  label: const Text('ຍົກເລີກ'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: const BorderSide(color: AppColors.greyLight),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
