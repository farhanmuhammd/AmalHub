import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createTransaction({
    required String type,
    required String title,
    required String category,
    required int amount,
    String? note,
    String source = 'manual',
  }) async {
    await _firestore.collection('transactions').add({
      'type': type,
      'title': title,
      'category': category,
      'amount': amount,
      'note': note,
      'source': source,
      'createdAt': Timestamp.now(),
    });
  }
}
