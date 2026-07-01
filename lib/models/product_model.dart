// ============================================================
// models/product_model.dart
// Immutable product model with Firestore serialisation.
// ============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/constants.dart';

class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.quantity,
    required this.category,
    required this.description,
    required this.favorite,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final int quantity;
  final String category;
  final String description;
  final bool favorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  // ── Firestore → Model ──────────────────────────────────
  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id: doc.id,
      name: data[FirestoreKeys.fieldName] as String? ?? '',
      quantity: (data[FirestoreKeys.fieldQuantity] as num?)?.toInt() ?? 0,
      category: data[FirestoreKeys.fieldCategory] as String? ?? 'Other',
      description: data[FirestoreKeys.fieldDescription] as String? ?? '',
      favorite: data[FirestoreKeys.fieldFavorite] as bool? ?? false,
      createdAt: (data[FirestoreKeys.fieldCreatedAt] as Timestamp?)
              ?.toDate() ??
          DateTime.now(),
      updatedAt: (data[FirestoreKeys.fieldUpdatedAt] as Timestamp?)
              ?.toDate() ??
          DateTime.now(),
    );
  }

  // ── Model → Firestore ──────────────────────────────────
  Map<String, dynamic> toFirestore() => {
    FirestoreKeys.fieldName: name,
    FirestoreKeys.fieldQuantity: quantity,
    FirestoreKeys.fieldCategory: category,
    FirestoreKeys.fieldDescription: description,
    FirestoreKeys.fieldFavorite: favorite,
    FirestoreKeys.fieldCreatedAt: Timestamp.fromDate(createdAt),
    FirestoreKeys.fieldUpdatedAt: Timestamp.fromDate(updatedAt),
  };

  // ── CopyWith ───────────────────────────────────────────
  ProductModel copyWith({
    String? id,
    String? name,
    int? quantity,
    String? category,
    String? description,
    bool? favorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      ProductModel(
        id: id ?? this.id,
        name: name ?? this.name,
        quantity: quantity ?? this.quantity,
        category: category ?? this.category,
        description: description ?? this.description,
        favorite: favorite ?? this.favorite,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  // ── Stock status helpers ───────────────────────────────
  bool get isOutOfStock => quantity == 0;
  bool get isLowStock => quantity > 0 && quantity <= 5;
  bool get isInStock => quantity > 5;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'ProductModel(id: $id, name: $name, quantity: $quantity)';
}
