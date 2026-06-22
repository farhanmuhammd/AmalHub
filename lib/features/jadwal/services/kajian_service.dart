import 'package:cloud_firestore/cloud_firestore.dart';

class KajianService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createKajian({
    required String title,
    required String speaker,
    required String location,
    required String description,
    required String category,
    required String date,
    required String startTime,
    required String endTime,
  }) async {
    await _firestore.collection('kajian').add({
      'title': title,
      'speaker': speaker,
      'location': location,
      'description': description,
      'category': category,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
      'createdAt': Timestamp.now(),
    });
  }

  Future<void> deleteKajian(String id) async {
    await _firestore.collection('kajian').doc(id).delete();
  }

  Future<void> updateKajian({
    required String id,
    required String title,
    required String speaker,
    required String location,
    required String description,
    required String category,
    required String date,
    required String startTime,
    required String endTime,
  }) async {
    await _firestore.collection('kajian').doc(id).update({
      'title': title,
      'speaker': speaker,
      'location': location,
      'description': description,
      'category': category,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
      'updatedAt': Timestamp.now(),
    });
  }
}
