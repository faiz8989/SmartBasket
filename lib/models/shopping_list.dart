import 'basket_item.dart';

class ShoppingList {
  final String id;
  final String name;
  final List<BasketItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isShared;

  const ShoppingList({
    required this.id,
    required this.name,
    this.items = const [],
    required this.createdAt,
    required this.updatedAt,
    this.isShared = false,
  });

  int get itemCount => items.length;

  ShoppingList copyWith({
    String? id,
    String? name,
    List<BasketItem>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isShared,
  }) {
    return ShoppingList(
      id: id ?? this.id,
      name: name ?? this.name,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isShared: isShared ?? this.isShared,
    );
  }
}
