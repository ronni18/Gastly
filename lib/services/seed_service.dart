import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';

class SeedService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> seedDefaultCategoriesIfEmpty(String uid) async {
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('categories')
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) return;

    final batch = _db.batch();
    for (final cat in AppConstants.defaultCategories) {
      final ref = _db
          .collection('users')
          .doc(uid)
          .collection('categories')
          .doc(const Uuid().v4());
      batch.set(ref, {
        'name': cat['name'],
        'type': cat['type'],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
}
