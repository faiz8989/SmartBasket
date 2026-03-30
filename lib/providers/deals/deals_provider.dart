import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/supermarkets.dart';
import '../../models/deal.dart';
import '../../repositories/mock/mock_deal_repository.dart';

final dealRepositoryProvider = Provider<MockDealRepository>((ref) {
  return MockDealRepository();
});

final selectedDealStoreProvider = StateProvider<Supermarket?>((ref) => null);

final allDealsProvider = Provider<List<Deal>>((ref) {
  final repo = ref.watch(dealRepositoryProvider);
  return repo.getActiveDeals();
});

final filteredDealsProvider = Provider<List<Deal>>((ref) {
  final deals = ref.watch(allDealsProvider);
  final selectedStore = ref.watch(selectedDealStoreProvider);

  if (selectedStore == null) return deals;
  return deals.where((d) => d.supermarket == selectedStore).toList();
});
