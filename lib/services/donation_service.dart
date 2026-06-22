import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DonationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> createDonation({
    required String category,
    required int amount,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User belum login');
    }

    final doc = await _firestore.collection('donations').add({
      'userId': user.uid,
      'userEmail': user.email,
      'category': category,
      'amount': amount,
      'status': 'success',
      'createdAt': Timestamp.now(),
    });

    return doc.id;
  }
}
