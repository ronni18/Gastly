import '../models/category_model.dart';
import '../services/firestore_service.dart';

class CategoryRepository {
  final FirestoreService _service;
  final String _uid;

  CategoryRepository(this._service, this._uid);

  Stream<List<CategoryModel>> watch() => _service.watchCategories(_uid);

  Future<void> add(CategoryModel cat) => _service.addCategory(_uid, cat);

  Future<void> update(CategoryModel cat) => _service.updateCategory(_uid, cat);

  Future<void> delete(String id) => _service.deleteCategory(_uid, id);
}
