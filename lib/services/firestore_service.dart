// ============================================================
// services/firestore_service.dart
// All Firestore CRUD operations isolated in one service class.
// ============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../utils/constants.dart';

class FirestoreService {
  FirestoreService._();

  /// Singleton instance
  static final FirestoreService instance = FirestoreService._();

  /// Reference to the 'products' collection
  final CollectionReference<Map<String, dynamic>> _collection =
      FirebaseFirestore.instance.collection(FirestoreKeys.collection);

  // ── Real-time stream ───────────────────────────────────

  /// Returns a live stream of all products ordered by [updatedAt] descending.
  Stream<List<ProductModel>> productsStream() {
    return _collection
        .orderBy(FirestoreKeys.fieldUpdatedAt, descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(ProductModel.fromFirestore)
              .toList(),
        );
  }

  // ── Create ─────────────────────────────────────────────

  /// Adds a new product document to Firestore.
  Future<void> addProduct({
    required String name,
    required int quantity,
    required String category,
    required String description,
    required bool favorite,
  }) async {
    final now = DateTime.now();
    final product = ProductModel(
      id: '', // Firestore will assign an id
      name: name.trim(),
      quantity: quantity,
      category: category,
      description: description.trim(),
      favorite: favorite,
      createdAt: now,
      updatedAt: now,
    );
    await _collection.add(product.toFirestore());
  }

  // ── Update ─────────────────────────────────────────────

  /// Updates an existing product document.
  Future<void> updateProduct({
    required String id,
    required String name,
    required int quantity,
    required String category,
    required String description,
    required bool favorite,
    required DateTime createdAt,
  }) async {
    final updated = ProductModel(
      id: id,
      name: name.trim(),
      quantity: quantity,
      category: category,
      description: description.trim(),
      favorite: favorite,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
    await _collection.doc(id).update(updated.toFirestore());
  }

  // ── Delete ─────────────────────────────────────────────

  /// Permanently removes a product document.
  Future<void> deleteProduct(String id) async {
    await _collection.doc(id).delete();
  }

  // ── Toggle favorite ────────────────────────────────────

  /// Flips the [favorite] flag on a product without a full read-modify-write.
  Future<void> toggleFavorite(String id, {required bool current}) async {
    await _collection.doc(id).update({
      FirestoreKeys.fieldFavorite: !current,
      FirestoreKeys.fieldUpdatedAt: Timestamp.fromDate(DateTime.now()),
    });
  }

  // ── Single fetch ───────────────────────────────────────

  /// One-time fetch of a single product by id.
  Future<ProductModel?> getProduct(String id) async {
    final doc = await _collection.doc(id).get();
    if (!doc.exists) return null;
    return ProductModel.fromFirestore(doc);
  }
}
