import '../core/constants/supermarkets.dart';

class PriceEntry {
  final String productId;
  final Supermarket supermarket;
  final double price;
  final double? pricePerUnit;
  final DateTime timestamp;
  final bool isPromotional;
  final String? promotionDescription;

  const PriceEntry({
    required this.productId,
    required this.supermarket,
    required this.price,
    this.pricePerUnit,
    required this.timestamp,
    this.isPromotional = false,
    this.promotionDescription,
  });

  PriceEntry copyWith({
    String? productId,
    Supermarket? supermarket,
    double? price,
    double? pricePerUnit,
    DateTime? timestamp,
    bool? isPromotional,
    String? promotionDescription,
  }) {
    return PriceEntry(
      productId: productId ?? this.productId,
      supermarket: supermarket ?? this.supermarket,
      price: price ?? this.price,
      pricePerUnit: pricePerUnit ?? this.pricePerUnit,
      timestamp: timestamp ?? this.timestamp,
      isPromotional: isPromotional ?? this.isPromotional,
      promotionDescription: promotionDescription ?? this.promotionDescription,
    );
  }
}
