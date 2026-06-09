import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String id;
  final String categoryId;
  final double amount;
  final DateTime date;
  final String notes;

  const TransactionModel({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.date,
    required this.notes,
  });

  factory TransactionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TransactionModel(
      id: doc.id,
      categoryId: data['categoryId'] as String,
      amount: (data['amount'] as num).toDouble(),
      date: (data['date'] as Timestamp).toDate(),
      notes: data['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toFirestore() => {
        'categoryId': categoryId,
        'amount': amount,
        'date': Timestamp.fromDate(date),
        'notes': notes,
      };

  TransactionModel copyWith({
    String? categoryId,
    double? amount,
    DateTime? date,
    String? notes,
  }) =>
      TransactionModel(
        id: id,
        categoryId: categoryId ?? this.categoryId,
        amount: amount ?? this.amount,
        date: date ?? this.date,
        notes: notes ?? this.notes,
      );
}
