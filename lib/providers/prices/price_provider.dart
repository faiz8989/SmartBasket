import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/supermarkets.dart';
import '../../models/price_entry.dart';
import '../../models/price_history_point.dart';
import '../../repositories/mock/mock_price_repository.dart';

final priceRepositoryProvider = Provider<MockPriceRepository>((ref) {
  return MockPriceRepository();
});

final productPricesProvider =
    Provider.family<Map<Supermarket, PriceEntry>, String>((ref, productId) {
  final repo = ref.watch(priceRepositoryProvider);
  return repo.getPricesForProduct(productId);
});

final cheapestPriceProvider =
    Provider.family<double?, String>((ref, productId) {
  final repo = ref.watch(priceRepositoryProvider);
  return repo.getCheapestPrice(productId);
});

final cheapestStoreProvider =
    Provider.family<Supermarket?, String>((ref, productId) {
  final repo = ref.watch(priceRepositoryProvider);
  return repo.getCheapestStore(productId);
});

final priceHistoryProvider =
    Provider.family<List<PriceHistoryPoint>, String>((ref, productId) {
  final repo = ref.watch(priceRepositoryProvider);
  return repo.getPriceHistory(productId, days: 30);
});
