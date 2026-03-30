import '../core/constants/supermarkets.dart';
import '../models/basket_item.dart';
import '../models/comparison_result.dart';
import '../models/substitution.dart';
import '../repositories/price_repository.dart';
import 'substitution_engine.dart';

class ComparisonEngine {
  final PriceRepository _priceRepository;
  final SubstitutionEngine? _substitutionEngine;

  ComparisonEngine(this._priceRepository, [this._substitutionEngine]);

  ComparisonResult compare(List<BasketItem> items) {
    if (items.isEmpty) {
      return ComparisonResult(
        items: items,
        storeBreakdowns: [],
        cheapestSingleStore: Supermarket.tesco,
        cheapestSingleTotal: 0,
        mixedStrategy: [],
        mixedTotal: 0,
        savingsVsAverage: 0,
        savingsVsMostExpensive: 0,
      );
    }

    // 1. Calculate single-store totals
    final storeBreakdowns = <StoreBreakdown>[];
    for (final store in Supermarket.values) {
      double total = 0;
      final itemPrices = <String, double>{};
      final missingItems = <String>[];

      for (final item in items) {
        final price = _priceRepository.getPrice(item.product.id, store);
        if (price != null) {
          final itemTotal = price.price * item.quantity;
          total += itemTotal;
          itemPrices[item.product.id] = price.price;
        } else {
          missingItems.add(item.product.name);
        }
      }

      storeBreakdowns.add(StoreBreakdown(
        supermarket: store,
        total: double.parse(total.toStringAsFixed(2)),
        itemPrices: itemPrices,
        missingItems: missingItems,
      ));
    }

    // Sort by total and assign ranks
    storeBreakdowns.sort((a, b) => a.total.compareTo(b.total));
    final rankedBreakdowns = <StoreBreakdown>[];
    for (var i = 0; i < storeBreakdowns.length; i++) {
      final bd = storeBreakdowns[i];
      rankedBreakdowns.add(StoreBreakdown(
        supermarket: bd.supermarket,
        total: bd.total,
        itemPrices: bd.itemPrices,
        missingItems: bd.missingItems,
        rank: i + 1,
      ));
    }

    final cheapestSingle = rankedBreakdowns.first;

    // 2. Calculate mixed-store (cherry-pick) strategy
    final mixedStrategy = <MixedBasketItem>[];
    double mixedTotal = 0;

    for (final item in items) {
      double? bestPrice;
      Supermarket? bestStore;

      for (final store in Supermarket.values) {
        final price = _priceRepository.getPrice(item.product.id, store);
        if (price != null && (bestPrice == null || price.price < bestPrice)) {
          bestPrice = price.price;
          bestStore = store;
        }
      }

      if (bestPrice != null && bestStore != null) {
        final totalForItem = bestPrice * item.quantity;
        mixedTotal += totalForItem;
        mixedStrategy.add(MixedBasketItem(
          item: item,
          cheapestStore: bestStore,
          price: bestPrice,
        ));
      }
    }
    mixedTotal = double.parse(mixedTotal.toStringAsFixed(2));

    // 3. Calculate savings metrics
    final averageTotal = rankedBreakdowns.isNotEmpty
        ? rankedBreakdowns.map((b) => b.total).reduce((a, b) => a + b) /
            rankedBreakdowns.length
        : 0.0;
    final mostExpensiveTotal = rankedBreakdowns.isNotEmpty
        ? rankedBreakdowns.last.total
        : 0.0;

    final bestTotal = mixedTotal < cheapestSingle.total
        ? mixedTotal
        : cheapestSingle.total;

    // 4. Get substitution suggestions
    List<Substitution> substitutions = [];
    if (_substitutionEngine != null) {
      substitutions = _substitutionEngine.findSubstitutions(items);
    }

    return ComparisonResult(
      items: items,
      storeBreakdowns: rankedBreakdowns,
      cheapestSingleStore: cheapestSingle.supermarket,
      cheapestSingleTotal: cheapestSingle.total,
      mixedStrategy: mixedStrategy,
      mixedTotal: mixedTotal,
      savingsVsAverage: double.parse((averageTotal - bestTotal).toStringAsFixed(2)),
      savingsVsMostExpensive: double.parse((mostExpensiveTotal - bestTotal).toStringAsFixed(2)),
      suggestedSubstitutions: substitutions,
    );
  }
}
