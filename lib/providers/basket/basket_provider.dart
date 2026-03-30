import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/basket.dart';
import '../../models/basket_item.dart';
import '../../models/product.dart';

class BasketNotifier extends StateNotifier<Basket> {
  BasketNotifier() : super(Basket(createdAt: DateTime.now()));

  void addItem(Product product, {int quantity = 1}) {
    final existingIndex = state.items.indexWhere((i) => i.product.id == product.id);
    if (existingIndex >= 0) {
      final updated = List<BasketItem>.from(state.items);
      updated[existingIndex] = updated[existingIndex].copyWith(
        quantity: updated[existingIndex].quantity + quantity,
      );
      state = state.copyWith(items: updated);
    } else {
      state = state.copyWith(
        items: [...state.items, BasketItem(product: product, quantity: quantity)],
      );
    }
  }

  void removeItem(String productId) {
    state = state.copyWith(
      items: state.items.where((i) => i.product.id != productId).toList(),
    );
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeItem(productId);
      return;
    }
    final updated = List<BasketItem>.from(state.items);
    final index = updated.indexWhere((i) => i.product.id == productId);
    if (index >= 0) {
      updated[index] = updated[index].copyWith(quantity: quantity);
      state = state.copyWith(items: updated);
    }
  }

  void clearBasket() {
    state = Basket(createdAt: DateTime.now());
  }

  bool containsProduct(String productId) {
    return state.items.any((i) => i.product.id == productId);
  }
}

final basketProvider = StateNotifierProvider<BasketNotifier, Basket>((ref) {
  return BasketNotifier();
});
