import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _categoriesRef(String uid) =>
      _db.collection('users').doc(uid).collection('categories');

  CollectionReference<Map<String, dynamic>> _transactionsRef(String uid) =>
      _db.collection('users').doc(uid).collection('transactions');

  // ── Categories ──────────────────────────────────────────────────────────────

  Stream<List<CategoryModel>> watchCategories(String uid) =>
      _categoriesRef(uid)
          .orderBy('createdAt')
          .snapshots()
          .map((s) => s.docs.map(CategoryModel.fromFirestore).toList());

  Future<void> addCategory(String uid, CategoryModel cat) =>
      _categoriesRef(uid).doc(cat.id).set(cat.toFirestore());

  Future<void> updateCategory(String uid, CategoryModel cat) =>
      _categoriesRef(uid).doc(cat.id).update(cat.toFirestore());

  Future<void> deleteCategory(String uid, String id) =>
      _categoriesRef(uid).doc(id).delete();

  // ── Transactions ─────────────────────────────────────────────────────────────

  Stream<List<TransactionModel>> watchTransactions(String uid) =>
      _transactionsRef(uid)
          .orderBy('date', descending: true)
          .snapshots()
          .map((s) => s.docs.map(TransactionModel.fromFirestore).toList());

  Future<void> addTransaction(String uid, TransactionModel tx) =>
      _transactionsRef(uid).doc(tx.id).set(tx.toFirestore());

  Future<void> updateTransaction(String uid, TransactionModel tx) =>
      _transactionsRef(uid).doc(tx.id).update(tx.toFirestore());

  Future<void> deleteTransaction(String uid, String id) =>
      _transactionsRef(uid).doc(id).delete();
}
