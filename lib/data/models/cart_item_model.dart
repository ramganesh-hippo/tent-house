// lib/data/models/cart_item_model.dart

import 'item_model.dart';

class CartItem {
  final ItemModel item;
  final int quantity;
  final String selectedSpec; // '' if item has specType == 'none'
  final bool wantsDelivery;

  CartItem({
    required this.item,
    required this.quantity,
    this.selectedSpec = '',
    required this.wantsDelivery,
  });

  double totalForDays(int days) {
    final itemCost = item.pricePerDay * days * quantity;
    final delivery =
        wantsDelivery && item.deliveryAvailable ? item.deliveryCharge : 0.0;
    return itemCost + delivery;
  }

  CartItem copyWith({
    int? quantity,
    String? selectedSpec,
    bool? wantsDelivery,
  }) {
    return CartItem(
      item: item,
      quantity: quantity ?? this.quantity,
      selectedSpec: selectedSpec ?? this.selectedSpec,
      wantsDelivery: wantsDelivery ?? this.wantsDelivery,
    );
  }
}
