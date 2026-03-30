import '../models/basket_item.dart';
import '../models/product.dart';
import '../models/substitution.dart';
import '../repositories/price_repository.dart';
import '../repositories/product_repository.dart';

class SubstitutionEngine {
  final ProductRepository _productRepository;
  final PriceRepository _priceRepository;

  SubstitutionEngine(this._productRepository, this._priceRepository);

  List<Substitution> findSubstitutions(List<BasketItem> items) {
    final substitutions = <Substitution>[];

    for (final item in items) {
      final product = item.product;
      if (product.isOwnBrand) continue; // Already cheapest tier

      final cheapestOriginal = _priceRepository.getCheapestPrice(product.id);
      if (cheapestOriginal == null) continue;

      // Find own-brand alternatives in the same category
      final categoryProducts = _productRepository.getProductsByCategory(product.category);
      for (final alt in categoryProducts) {
        if (alt.id == product.id) continue;
        if (!alt.isOwnBrand) continue;

        // Check the product names are similar enough to be a substitution
        if (!_isSimilarProduct(product, alt)) continue;

        final cheapestAlt = _priceRepository.getCheapestPrice(alt.id);
        if (cheapestAlt == null) continue;

        final savings = cheapestOriginal - cheapestAlt;
        if (savings > 0.05) {
          substitutions.add(Substitution(
            original: product,
            alternative: alt,
            savingsAmount: double.parse(savings.toStringAsFixed(2)),
            savingsPercent: double.parse(
              ((savings / cheapestOriginal) * 100).toStringAsFixed(1)),
            reason: SubstitutionReason.ownBrandAlternative,
            explanation: 'Save by switching to the own-brand version',
          ));
        }
      }

      // Find cheaper branded alternatives
      for (final alt in categoryProducts) {
        if (alt.id == product.id) continue;
        if (alt.isOwnBrand) continue; // Already handled above
        if (!_isSimilarProduct(product, alt)) continue;

        final cheapestAlt = _priceRepository.getCheapestPrice(alt.id);
        if (cheapestAlt == null) continue;

        final savings = cheapestOriginal - cheapestAlt;
        if (savings > 0.10) {
          substitutions.add(Substitution(
            original: product,
            alternative: alt,
            savingsAmount: double.parse(savings.toStringAsFixed(2)),
            savingsPercent: double.parse(
              ((savings / cheapestOriginal) * 100).toStringAsFixed(1)),
            reason: SubstitutionReason.cheaperBrand,
            explanation: 'Try ${alt.brand ?? alt.name} for a lower price',
          ));
        }
      }
    }

    // Sort by savings amount descending
    substitutions.sort((a, b) => b.savingsAmount.compareTo(a.savingsAmount));
    return substitutions;
  }

  bool _isSimilarProduct(Product original, Product alternative) {
    final origWords = original.name.toLowerCase().split(RegExp(r'\s+'));
    final altWords = alternative.name.toLowerCase().split(RegExp(r'\s+'));

    // Remove brand, size, quantity words
    final skipWords = {'g', 'kg', 'ml', 'l', 'x', 'pack', 'x2', 'x4', 'x6', 'x8', 'x10'};
    final origKey = origWords.where((w) =>
        !skipWords.contains(w) &&
        w != original.brand?.toLowerCase() &&
        !RegExp(r'^\d+$').hasMatch(w)
    ).toSet();
    final altKey = altWords.where((w) =>
        !skipWords.contains(w) &&
        w != alternative.brand?.toLowerCase() &&
        !RegExp(r'^\d+$').hasMatch(w)
    ).toSet();

    // At least 50% of key words should overlap
    if (origKey.isEmpty || altKey.isEmpty) return false;
    final overlap = origKey.intersection(altKey).length;
    final minLen = origKey.length < altKey.length ? origKey.length : altKey.length;
    return overlap >= (minLen * 0.5);
  }
}
