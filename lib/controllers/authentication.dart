import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_modi.dart';

class Authentication{
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<UseModel?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
         password: password
         );

         User? user = result.user;

         if (user != null) {
          DocumentSnapshot doc = 
          await _db.collection('users').doc(user.uid).get();
          return UseModel?.fromFirestore(doc);
         }
    } catch (e) {
      rethrow;
    }

    return null;
  }
  Future<String?>getUserRole(String uid) async {
    DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return (doc.data() as Map<String, dynamic>)['role'];
    }
    return null;
  }
}