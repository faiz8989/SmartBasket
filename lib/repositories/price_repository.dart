import '../core/constants/supermarkets.dart';
import '../models/price_entry.dart';
import '../models/price_history_point.dart';

abstract class PriceRepository {
  Map<Supermarket, PriceEntry> getPricesForProduct(String productId);
  PriceEntry? getPrice(String productId, Supermarket supermarket);
  double? getCheapestPrice(String productId);
  Supermarket? getCheapestStore(String productId);
  List<PriceHistoryPoint> getPriceHistory(String productId, {int days = 30});
}
