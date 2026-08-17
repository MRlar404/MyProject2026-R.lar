class Address {
  final String id;
  String name;
  String province;
  String city;
  String village;
  String phoneNumber;

  Address({
    required this.id,
    this.name = '',
    this.province = '',
    this.city = '',
    this.village = '',
    this.phoneNumber = '',
  });

  bool get isComplete =>
      name.isNotEmpty &&
      province.isNotEmpty &&
      city.isNotEmpty &&
      village.isNotEmpty &&
      phoneNumber.isNotEmpty;

  // Convert Address to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'province': province,
      'city': city,
      'village': village,
      'phoneNumber': phoneNumber,
    };
  }

  // Create Address from Firestore Map
  factory Address.fromMap(Map<String, dynamic> data) {
    return Address(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      province: data['province'] ?? '',
      city: data['city'] ?? '',
      village: data['village'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
    );
  }

  // Copy with method for updates
  Address copyWith({
    String? id,
    String? name,
    String? province,
    String? city,
    String? village,
    String? phoneNumber,
  }) {
    return Address(
      id: id ?? this.id,
      name: name ?? this.name,
      province: province ?? this.province,
      city: city ?? this.city,
      village: village ?? this.village,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }
}
