import '../models/product.dart';

abstract class ProductRepository {
  List<Product> getAllProducts();
  Product? getProductById(String id);
  List<Product> searchProducts(String query);
  List<Product> getProductsByCategory(String category);
  List<Product> getProductsByDietaryTag(String tag);
  List<String> getCategories();
}
