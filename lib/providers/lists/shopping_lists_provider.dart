import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/basket_item.dart';
import '../../models/shopping_list.dart';

class ShoppingListsNotifier extends StateNotifier<List<ShoppingList>> {
  ShoppingListsNotifier() : super([]);

  static const _uuid = Uuid();

  void createList(String name) {
    final now = DateTime.now();
    state = [
      ...state,
      ShoppingList(
        id: _uuid.v4(),
        name: name,
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }

  void deleteList(String id) {
    state = state.where((l) => l.id != id).toList();
  }

  void renameList(String id, String newName) {
    state = state.map((l) {
      if (l.id == id) {
        return l.copyWith(name: newName, updatedAt: DateTime.now());
      }
      return l;
    }).toList();
  }

  void addItemToList(String listId, BasketItem item) {
    state = state.map((l) {
      if (l.id == listId) {
        final existing = l.items.indexWhere((i) => i.product.id == item.product.id);
        if (existing >= 0) {
          final updated = List<BasketItem>.from(l.items);
          updated[existing] = updated[existing].copyWith(
            quantity: updated[existing].quantity + item.quantity,
          );
          return l.copyWith(items: updated, updatedAt: DateTime.now());
        }
        return l.copyWith(
          items: [...l.items, item],
          updatedAt: DateTime.now(),
        );
      }
      return l;
    }).toList();
  }

  void removeItemFromList(String listId, String productId) {
    state = state.map((l) {
      if (l.id == listId) {
        return l.copyWith(
          items: l.items.where((i) => i.product.id != productId).toList(),
          updatedAt: DateTime.now(),
        );
      }
      return l;
    }).toList();
  }

  ShoppingList? getList(String id) {
    try {
      return state.firstWhere((l) => l.id == id);
    } catch (_) {
      return null;
    }
  }
}

final shoppingListsProvider =
    StateNotifierProvider<ShoppingListsNotifier, List<ShoppingList>>((ref) {
  return ShoppingListsNotifier();
});
