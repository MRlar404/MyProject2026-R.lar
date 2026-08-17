class Product {
  final String id;
  final String name;
  final double price;
  final String image;
  final String description;
  int quantity;
  bool isSelected;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    this.description = '',
    this.quantity = 1,
    this.isSelected = false,
  });

  double get totalPrice => price * quantity;

  // Convert Product to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'image': image,
      'description': description,
      'quantity': quantity,
      'isSelected': isSelected,
    };
  }

  // Create Product from Randa Store JSON format
  factory Product.fromRandaJson(Map<String, dynamic> data) {
    // Parse price string like "150000kip"
    double parsedPrice = 0;
    String priceStr = data['Price'] ?? '0';
    if (priceStr.toLowerCase().contains('kip')) {
      parsedPrice = double.tryParse(priceStr.toLowerCase().replaceAll('kip', '').trim()) ?? 0;
    } else {
      parsedPrice = double.tryParse(priceStr) ?? 0;
    }

    return Product(
      id: data['id']?.toString() ?? '',
      name: data['name'] ?? '',
      price: parsedPrice,
      image: data['image'] ?? 'assets/images/water.svg', // Default image if missing
      description: data['description'] ?? '',
    );
  }

  // Convert Product to Randa Store JSON format
  Map<String, dynamic> toRandaJson() {
    return {
      'id': id,
      'name': name,
      'Price': '${price.toInt()}kip',
    };
  }

  // Copy with method for updates
  Product copyWith({
    String? id,
    String? name,
    double? price,
    String? image,
    String? description,
    int? quantity,
    bool? isSelected,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      image: image ?? this.image,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
