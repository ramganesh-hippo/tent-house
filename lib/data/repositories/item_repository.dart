// lib/data/repositories/item_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item_model.dart';
import '../../core/constants/app_constants.dart';

class ItemRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _itemsCollection =>
      _firestore.collection(AppConstants.itemsCollection);

  // Add new item (Owner only)
  Future<String> addItem(ItemModel item) async {
    final docRef = await _itemsCollection.add(item.toMap());
    return docRef.id;
  }

  // Update item (Owner only)
  Future<void> updateItem(ItemModel item) async {
    await _itemsCollection.doc(item.id).update(item.toMap());
  }

  // Delete / Deactivate item
  Future<void> deactivateItem(String itemId) async {
    await _itemsCollection.doc(itemId).update({
      'isActive': false,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> activateItem(String itemId) async {
    await _itemsCollection.doc(itemId).update({
      'isActive': true,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> deleteItem(String itemId) async {
    await _itemsCollection.doc(itemId).delete();
  }

  // Get owner's items stream
  Stream<List<ItemModel>> getOwnerItemsStream(String ownerId) {
    return _itemsCollection
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                ItemModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // Get all active items for user browsing
  Stream<List<ItemModel>> getAllActiveItemsStream({String? city}) {
    Query query = _itemsCollection.where('isActive', isEqualTo: true);

    if (city != null && city.isNotEmpty) {
      query = query.where('city', isEqualTo: city);
    }

    return query
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                ItemModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // Get items by category
  Stream<List<ItemModel>> getItemsByCategoryStream(String categoryId,
      {String? city}) {
    Query query = _itemsCollection
        .where('isActive', isEqualTo: true)
        .where('categoryId', isEqualTo: categoryId);

    if (city != null && city.isNotEmpty) {
      query = query.where('city', isEqualTo: city);
    }

    return query.snapshots().map((snapshot) => snapshot.docs
        .map((doc) =>
            ItemModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  // Get single item
  Future<ItemModel?> getItemById(String itemId) async {
    final doc = await _itemsCollection.doc(itemId).get();
    if (doc.exists) {
      return ItemModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  // Update available quantity after booking
  Future<void> updateAvailableQuantity(
      String itemId, int quantityChange) async {
    await _firestore.runTransaction((transaction) async {
      final ref = _itemsCollection.doc(itemId);
      final snapshot = await transaction.get(ref);
      if (snapshot.exists) {
        final current = (snapshot.data() as Map<String, dynamic>)['availableQuantity'] ?? 0;
        final newQty = current + quantityChange;
        transaction.update(ref, {
          'availableQuantity': newQty.clamp(0, 9999),
          'updatedAt': DateTime.now().millisecondsSinceEpoch,
        });
      }
    });
  }
}
