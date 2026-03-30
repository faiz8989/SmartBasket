import '../core/constants/supermarkets.dart';
import '../models/deal.dart';

abstract class DealRepository {
  List<Deal> getAllDeals();
  List<Deal> getDealsByStore(Supermarket supermarket);
  List<Deal> getDealsForProduct(String productId);
  List<Deal> getActiveDeals();
}
