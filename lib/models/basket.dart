import 'basket_item.dart';

class Basket {
  final String name;
  final List<BasketItem> items;
  final DateTime createdAt;

  const Basket({
    this.name = 'My Basket',
    this.items = const [],
    required this.createdAt,
  });

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  int get uniqueItemCount => items.length;

  bool get isEmpty => items.isEmpty;

  Basket copyWith({
    String? name,
    List<BasketItem>? items,
    DateTime? createdAt,
  }) {
    return Basket(
      name: name ?? this.name,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
