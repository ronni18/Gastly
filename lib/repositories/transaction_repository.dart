import '../models/transaction_model.dart';
import '../services/firestore_service.dart';

class TransactionRepository {
  final FirestoreService _service;
  final String _uid;

  TransactionRepository(this._service, this._uid);

  Stream<List<TransactionModel>> watch() => _service.watchTransactions(_uid);

  Future<void> add(TransactionModel tx) => _service.addTransaction(_uid, tx);

  Future<void> update(TransactionModel tx) => _service.updateTransaction(_uid, tx);

  Future<void> delete(String id) => _service.deleteTransaction(_uid, id);
}
