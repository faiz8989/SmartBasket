import '../core/constants/supermarkets.dart';

class PriceHistoryPoint {
  final double price;
  final DateTime date;
  final Supermarket supermarket;

  const PriceHistoryPoint({
    required this.price,
    required this.date,
    required this.supermarket,
  });
}
