import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category_model.dart';
import '../repositories/category_repository.dart';
import '../services/firestore_service.dart';

final firestoreServiceProvider =
    Provider<FirestoreService>((_) => FirestoreService());

final categoryRepositoryProvider =
    Provider.family<CategoryRepository, String>(
  (ref, uid) => CategoryRepository(ref.watch(firestoreServiceProvider), uid),
);

final categoriesProvider =
    StreamProvider.family<List<CategoryModel>, String>(
  (ref, uid) => ref.watch(categoryRepositoryProvider(uid)).watch(),
);
