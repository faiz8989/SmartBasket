import '../core/constants/supermarkets.dart';
import 'basket_item.dart';
import 'substitution.dart';

class StoreBreakdown {
  final Supermarket supermarket;
  final double total;
  final Map<String, double> itemPrices;
  final List<String> missingItems;
  final int rank;

  const StoreBreakdown({
    required this.supermarket,
    required this.total,
    required this.itemPrices,
    this.missingItems = const [],
    this.rank = 0,
  });
}

class MixedBasketItem {
  final BasketItem item;
  final Supermarket cheapestStore;
  final double price;

  const MixedBasketItem({
    required this.item,
    required this.cheapestStore,
    required this.price,
  });
}

class ComparisonResult {
  final List<BasketItem> items;
  final List<StoreBreakdown> storeBreakdowns;
  final Supermarket cheapestSingleStore;
  final double cheapestSingleTotal;
  final List<MixedBasketItem> mixedStrategy;
  final double mixedTotal;
  final double savingsVsAverage;
  final double savingsVsMostExpensive;
  final List<Substitution> suggestedSubstitutions;

  const ComparisonResult({
    required this.items,
    required this.storeBreakdowns,
    required this.cheapestSingleStore,
    required this.cheapestSingleTotal,
    required this.mixedStrategy,
    required this.mixedTotal,
    required this.savingsVsAverage,
    required this.savingsVsMostExpensive,
    this.suggestedSubstitutions = const [],
  });

  double get bestSavings => savingsVsAverage > 0 ? savingsVsAverage : 0;

  bool get isMixedBetter =>
      mixedTotal < cheapestSingleTotal &&
      (cheapestSingleTotal - mixedTotal) > 2.0;
}
