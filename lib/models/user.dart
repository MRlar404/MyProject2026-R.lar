import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String id;
  final String username;
  final String phoneNumber;
  final String? email;
  final String? profilePicture;
  final DateTime? createdAt;

  User({
    required this.id,
    required this.username,
    required this.phoneNumber,
    this.email,
    this.profilePicture,
    this.createdAt,
  });

  // Convert User to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'phoneNumber': phoneNumber,
      'email': email,
      'profilePicture': profilePicture,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }

  // Create User from Firestore Map
  factory User.fromMap(Map<String, dynamic> data, String documentId) {
    return User(
      id: documentId,
      username: data['username'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      email: data['email'],
      profilePicture: data['profilePicture'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  // Copy with method for updates
  User copyWith({
    String? id,
    String? username,
    String? phoneNumber,
    String? email,
    String? profilePicture,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      profilePicture: profilePicture ?? this.profilePicture,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
