import 'package:cloud_firestore/cloud_firestore.dart';
import 'product.dart';
import 'address.dart';

enum OrderStatus { pending, processing, shipping, delivered, cancelled }

class Order {
  final String id;
  final String userId;
  final List<OrderItem> items;
  final Address address;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final double totalPrice;
  final dynamic timestamp; // Firestore server timestamp

  Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.address,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    required this.totalPrice,
    this.timestamp,
  });

  String getStatusLabel() {
    switch (status) {
      case OrderStatus.pending:
      case OrderStatus.processing:
        return 'ກຳລັງດຳເນີນການ';
      case OrderStatus.shipping:
        return 'ກຳລັງຈັດສົ່ງ';
      case OrderStatus.delivered:
        return 'ຈັດສົ່ງແລ້ວ';
      case OrderStatus.cancelled:
        return 'ຍົກເລີກແລ້ວ';
    }
  }

  bool get canEdit => status == OrderStatus.processing;
  bool get canCancel => status == OrderStatus.processing || status == OrderStatus.shipping;

  // Convert Order to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'items': items.map((item) => item.toMap()).toList(),
      'address': address.toMap(),
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'totalPrice': totalPrice,
      'timestamp': timestamp ?? FieldValue.serverTimestamp(),
    };
  }

  // Create Order from Firestore Map
  factory Order.fromMap(Map<String, dynamic> data, String documentId) {
    return Order(
      id: documentId,
      userId: data['userId'] ?? '',
      items: (data['items'] as List<dynamic>?)
              ?.map((item) => OrderItem.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
      address: Address.fromMap(data['address'] as Map<String, dynamic>),
      status: OrderStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => OrderStatus.pending,
      ),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      totalPrice: (data['totalPrice'] ?? 0).toDouble(),
      timestamp: data['timestamp'],
    );
  }

  // Copy with method for updates
  Order copyWith({
    String? id,
    String? userId,
    List<OrderItem>? items,
    Address? address,
    OrderStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? totalPrice,
    dynamic timestamp,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      address: address ?? this.address,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      totalPrice: totalPrice ?? this.totalPrice,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}

class OrderItem {
  final String productId;
  final String productName;
  final String productImage;
  final int quantity;
  final double price;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.quantity,
    required this.price,
  });

  double get totalPrice => price * quantity;

  // Convert OrderItem to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'productImage': productImage,
      'quantity': quantity,
      'price': price,
    };
  }

  // Create OrderItem from Firestore Map
  factory OrderItem.fromMap(Map<String, dynamic> data) {
    return OrderItem(
      productId: data['productId'] ?? '',
      productName: data['productName'] ?? '',
      productImage: data['productImage'] ?? '',
      quantity: data['quantity'] ?? 0,
      price: (data['price'] ?? 0).toDouble(),
    );
  }

  // Create from Product model
  factory OrderItem.fromProduct(Product product, int quantity) {
    return OrderItem(
      productId: product.id,
      productName: product.name,
      productImage: product.image,
      quantity: quantity,
      price: product.price,
    );
  }
}
