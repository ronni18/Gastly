import 'package:cloud_firestore/cloud_firestore.dart';

enum CategoryType { fixed, variable }

extension CategoryTypeLabel on CategoryType {
  String get label => this == CategoryType.fixed ? 'Fijo' : 'Variable';
  String get value => this == CategoryType.fixed ? 'fixed' : 'variable';
}

class CategoryModel {
  final String id;
  final String name;
  final CategoryType type;
  final DateTime createdAt;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.createdAt,
  });

  factory CategoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CategoryModel(
      id: doc.id,
      name: data['name'] as String,
      type: data['type'] == 'fixed' ? CategoryType.fixed : CategoryType.variable,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'type': type.value,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  CategoryModel copyWith({String? id, String? name, CategoryType? type}) =>
      CategoryModel(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type ?? this.type,
        createdAt: createdAt,
      );
}
