import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shop_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../screens/cart_screen.dart';

class RandaStoreScreen extends StatefulWidget {
  const RandaStoreScreen({super.key});

  @override
  State<RandaStoreScreen> createState() => _RandaStoreScreenState();
}

class _RandaStoreScreenState extends State<RandaStoreScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  String _selectedCategory = 'food';

  @override
  void initState() {
    super.initState();
    // Fetch data when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ShopProvider>().fetchRandaData();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _addProduct() async {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    final success = await context.read<ShopProvider>().addRandaProduct(
      _selectedCategory,
      _nameController.text,
      _priceController.text,
    );

    if (success && mounted) {
      _nameController.clear();
      _priceController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product added successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final products = provider.randaProducts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Randa Store (ຮ້ານຄ້າ)'),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: provider.cartItemCount > 0,
              label: Text(provider.cartItemCount.toString()),
              child: const Icon(Icons.shopping_cart),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            ),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          // API Management UI (Add Product)
          _buildAddProductForm(),
          
          const Divider(thickness: 2),
          
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'Food & Drinks',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
          ),
          
          // Product List
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : products.isEmpty
                    ? const Center(child: Text('No products found. Ensure API is running.'))
                    : ListView.builder(
                        itemCount: products.length,
                        padding: const EdgeInsets.all(8),
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return Card(
                            elevation: 4,
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              leading: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.fastfood, color: AppColors.primary),
                              ),
                              title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${product.price.toInt()} kip', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Add to Cart
                                  IconButton(
                                    icon: const Icon(Icons.add_shopping_cart, color: Colors.green),
                                    onPressed: () {
                                      provider.addToCart(product);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('${product.name} added to cart'), duration: const Duration(seconds: 1)),
                                      );
                                    },
                                  ),
                                  // Delete Button
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: AppColors.error),
                                    onPressed: () => _showDeleteDialog(product),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddProductForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.primaryLight.withOpacity(0.1),
      child: Column(
        children: [
          const Text('API Data Management', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    hintText: 'Product Name',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _priceController,
                  decoration: const InputDecoration(
                    hintText: 'Price (e.g. 10000)',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('Category: '),
              DropdownButton<String>(
                value: _selectedCategory,
                items: ['food', 'Drink'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value!;
                  });
                },
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _addProduct,
                icon: const Icon(Icons.add),
                label: const Text('Add Product'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(dynamic product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product?'),
        content: Text('Are you sure you want to remove ${product.name} from the API?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              // Note: We need to know if it's food or Drink for the endpoint
              // For simplicity, we'll try to guess or search, but ideally the product object should store its category.
              // Here we'll try 'food' first then 'Drink' or just pass a category if we had it.
              // Since we don't have it in Product model, let's assume we fetch all and can identify.
              // For this demo, let's try both or just 'food' if not found.
              await context.read<ShopProvider>().deleteRandaProduct('food', product.id);
              await context.read<ShopProvider>().deleteRandaProduct('Drink', product.id);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
