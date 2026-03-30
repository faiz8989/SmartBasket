import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/product.dart';
import '../../repositories/mock/mock_product_repository.dart';

final productRepositoryProvider = Provider<MockProductRepository>((ref) {
  return MockProductRepository();
});

final searchQueryProvider = StateProvider<String>((ref) => '');

final selectedCategoryProvider = StateProvider<String?>((ref) => null);

final searchResultsProvider = Provider<List<Product>>((ref) {
  final query = ref.watch(searchQueryProvider);
  final category = ref.watch(selectedCategoryProvider);
  final repo = ref.watch(productRepositoryProvider);

  if (query.isNotEmpty) {
    var results = repo.searchProducts(query);
    if (category != null) {
      results = results.where((p) => p.category == category).toList();
    }
    return results;
  }

  if (category != null) {
    return repo.getProductsByCategory(category);
  }

  return [];
});

final categoriesProvider = Provider<List<String>>((ref) {
  final repo = ref.watch(productRepositoryProvider);
  return repo.getCategories();
});

final allProductsProvider = Provider<List<Product>>((ref) {
  final repo = ref.watch(productRepositoryProvider);
  return repo.getAllProducts();
});
