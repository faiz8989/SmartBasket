import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/supermarkets.dart';
import '../../models/comparison_result.dart';
import '../../repositories/mock/mock_price_repository.dart';
import '../../repositories/mock/mock_product_repository.dart';
import '../../services/comparison_engine.dart';
import '../../services/substitution_engine.dart';
import '../user/preferences_provider.dart';
import 'basket_provider.dart';

final basketComparisonProvider = Provider<ComparisonResult>((ref) {
  final basket = ref.watch(basketProvider);
  final prefs = ref.watch(preferencesProvider);
  final priceRepo = MockPriceRepository();
  final productRepo = MockProductRepository();
  final substitutionEngine = SubstitutionEngine(productRepo, priceRepo);
  final engine = ComparisonEngine(priceRepo, substitutionEngine);
  final result = engine.compare(basket.items);

  // Filter store breakdowns by user's enabled stores
  if (prefs.enabledStores.length < Supermarket.values.length) {
    final filtered = result.storeBreakdowns
        .where((bd) => prefs.enabledStores.contains(bd.supermarket))
        .toList();
    if (filtered.isNotEmpty) {
      // Re-rank
      final reranked = <StoreBreakdown>[];
      for (var i = 0; i < filtered.length; i++) {
        reranked.add(StoreBreakdown(
          supermarket: filtered[i].supermarket,
          total: filtered[i].total,
          itemPrices: filtered[i].itemPrices,
          missingItems: filtered[i].missingItems,
          rank: i + 1,
        ));
      }
      return ComparisonResult(
        items: result.items,
        storeBreakdowns: reranked,
        cheapestSingleStore: reranked.first.supermarket,
        cheapestSingleTotal: reranked.first.total,
        mixedStrategy: result.mixedStrategy
            .where((m) => prefs.enabledStores.contains(m.cheapestStore))
            .toList(),
        mixedTotal: result.mixedTotal,
        savingsVsAverage: result.savingsVsAverage,
        savingsVsMostExpensive: result.savingsVsMostExpensive,
        suggestedSubstitutions: result.suggestedSubstitutions,
      );
    }
  }
  return result;
});
