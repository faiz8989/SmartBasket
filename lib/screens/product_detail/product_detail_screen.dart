import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/basket/basket_provider.dart';
import '../../providers/deals/deals_provider.dart';
import '../../providers/prices/price_provider.dart';
import '../../providers/products/product_search_provider.dart';
import '../../shared_widgets/sb_card.dart';
import '../../shared_widgets/store_logo.dart';
import '../../shared_widgets/savings_badge.dart';
import 'widgets/price_history_chart.dart';

class ProductDetailScreen extends ConsumerWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productRepositoryProvider).getProductById(productId);
    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Product not found')),
      );
    }

    final prices = ref.watch(productPricesProvider(productId));
    final deals = ref.watch(dealRepositoryProvider).getDealsForProduct(productId);
    final inBasket = ref.watch(basketProvider).items.any((i) => i.product.id == productId);

    // Sort prices by value
    final sortedPrices = prices.entries.toList()
      ..sort((a, b) => a.value.price.compareTo(b.value.price));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product header
            SbCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          _categoryIcon(product.category),
                          size: 32,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(product.name, style: AppTextStyles.heading3),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                if (product.brand != null)
                                  Text('${product.brand} \u2022 ', style: AppTextStyles.bodySmall),
                                Text(_capitalise(product.category), style: AppTextStyles.bodySmall),
                              ],
                            ),
                            if (product.dietaryTags.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 4,
                                children: product.dietaryTags.map((tag) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.savingsGreenLight,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(tag, style: AppTextStyles.labelSmall.copyWith(
                                    color: AppColors.savingsGreen, fontSize: 10)),
                                )).toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Prices at each store
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text('Prices Across Stores', style: AppTextStyles.heading4),
            ),
            ...sortedPrices.asMap().entries.map((entry) {
              final index = entry.key;
              final store = entry.value.key;
              final priceEntry = entry.value.value;
              final isCheapest = index == 0;

              return SbCard(
                border: isCheapest ? Border.all(color: AppColors.savingsGreen, width: 2) : null,
                child: Row(
                  children: [
                    StoreLogo(supermarket: store, size: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(store.displayName, style: AppTextStyles.labelLarge),
                          if (priceEntry.isPromotional && priceEntry.promotionDescription != null)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.promoOrangeLight,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                priceEntry.promotionDescription!,
                                style: AppTextStyles.labelSmall.copyWith(color: AppColors.promoOrange),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.format(priceEntry.price),
                          style: AppTextStyles.price.copyWith(
                            color: isCheapest ? AppColors.savingsGreen : AppColors.textPrimary,
                          ),
                        ),
                        if (priceEntry.pricePerUnit != null)
                          Text(
                            '${priceEntry.pricePerUnit!.toStringAsFixed(1)}p/100${product.unit == 'litre' ? 'ml' : 'g'}',
                            style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary),
                          ),
                        if (isCheapest)
                          Text('CHEAPEST', style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.savingsGreen, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ],
                ),
              );
            }),

            // Price history chart
            PriceHistoryChart(productId: productId),

            // Active deals
            if (deals.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text('Active Deals', style: AppTextStyles.heading4),
              ),
              ...deals.map((deal) => SbCard(
                child: Row(
                  children: [
                    StoreLogo(supermarket: deal.supermarket, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(deal.description, style: AppTextStyles.labelLarge),
                          Text(deal.typeLabel, style: AppTextStyles.bodySmall),
                          if (!deal.isGenuineSaving && deal.warningMessage != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.warning_amber_rounded,
                                    color: AppColors.promoOrange, size: 14),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    deal.warningMessage!,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.promoOrange,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    SavingsBadge(savings: deal.savingsAmount),
                  ],
                ),
              )),
            ],

            const SizedBox(height: 100),
          ],
        ),
      ),

      // Add to basket FAB
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                if (!inBasket) {
                  HapticFeedback.mediumImpact();
                  ref.read(basketProvider.notifier).addItem(product);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${product.name} added to basket'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                } else {
                  context.go('/basket');
                }
              },
              icon: Icon(inBasket ? Icons.shopping_basket_rounded : Icons.add_shopping_cart_rounded),
              label: Text(inBasket ? 'View in Basket' : 'Add to Basket'),
              style: ElevatedButton.styleFrom(
                backgroundColor: inBasket ? AppColors.deepBlue : AppColors.primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _capitalise(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'dairy': return Icons.egg_alt_rounded;
      case 'bakery': return Icons.bakery_dining_rounded;
      case 'produce': return Icons.eco_rounded;
      case 'meat': return Icons.restaurant_rounded;
      case 'frozen': return Icons.ac_unit_rounded;
      case 'pantry': return Icons.kitchen_rounded;
      case 'drinks': return Icons.local_drink_rounded;
      case 'snacks': return Icons.cookie_rounded;
      case 'household': return Icons.cleaning_services_rounded;
      case 'baby': return Icons.child_care_rounded;
      case 'ready meals': return Icons.dinner_dining_rounded;
      case 'personal care': return Icons.face_rounded;
      default: return Icons.category_rounded;
    }
  }
}
