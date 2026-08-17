import 'package:cloud_firestore/cloud_firestore.dart';

class UseModel {
  final String uid;
  final String email;
  final String role;

  UseModel({required this.uid, required this.email, required this.role});

  factory UseModel.fromFirestore(DocumentSnapshot doc) {

    if(!doc.exists) {
      throw Exception('User document ${doc.id} does not exist');
    }

    final rawData = doc.data();
    if (rawData == null) {
      return UseModel(uid: doc.id, email: 'Missing Data', role: 'employee');
    }
    Map<String, dynamic>data = doc.data() as Map<String,dynamic>;
    return UseModel(
      uid: doc.id,
       email: data['email'] ?? 'unknown@domain.com',
        role: data['role'] ?? 'employee',
        );
  }
}