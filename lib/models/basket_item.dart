import 'product.dart';

class BasketItem {
  final Product product;
  final int quantity;

  const BasketItem({
    required this.product,
    this.quantity = 1,
  });

  BasketItem copyWith({
    Product? product,
    int? quantity,
  }) {
    return BasketItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BasketItem && product.id == other.product.id;

  @override
  int get hashCode => product.id.hashCode;
}
