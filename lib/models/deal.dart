import '../core/constants/supermarkets.dart';

enum DealType {
  priceDrop,
  multibuy,
  bogof,
  percentOff,
  mealDeal,
  clubcard,
}

class Deal {
  final String id;
  final String productId;
  final String productName;
  final Supermarket supermarket;
  final DealType type;
  final String description;
  final double originalPrice;
  final double dealPrice;
  final DateTime startDate;
  final DateTime endDate;
  final bool isGenuineSaving;
  final String? warningMessage;

  const Deal({
    required this.id,
    required this.productId,
    required this.productName,
    required this.supermarket,
    required this.type,
    required this.description,
    required this.originalPrice,
    required this.dealPrice,
    required this.startDate,
    required this.endDate,
    this.isGenuineSaving = true,
    this.warningMessage,
  });

  double get savingsAmount => originalPrice - dealPrice;
  double get savingsPercent =>
      originalPrice > 0 ? (savingsAmount / originalPrice) * 100 : 0;

  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }

  String get typeLabel {
    switch (type) {
      case DealType.priceDrop:
        return 'Price Drop';
      case DealType.multibuy:
        return 'Multi-buy';
      case DealType.bogof:
        return 'BOGOF';
      case DealType.percentOff:
        return '% Off';
      case DealType.mealDeal:
        return 'Meal Deal';
      case DealType.clubcard:
        return 'Clubcard';
    }
  }
}
