import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/basket/basket_provider.dart';
import '../../providers/basket/basket_comparison_provider.dart';
import '../../providers/deals/deals_provider.dart';
import '../../providers/products/product_search_provider.dart';
import '../../shared_widgets/sb_card.dart';
import '../../shared_widgets/store_logo.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final basket = ref.watch(basketProvider);
    final deals = ref.watch(allDealsProvider);
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.shopping_basket_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Text('SmartBasket', style: AppTextStyles.heading3),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            onPressed: () => context.push('/barcode'),
            tooltip: 'Scan barcode',
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // Savings summary card
            _SavingsSummaryCard(basket: basket, ref: ref),

            const SizedBox(height: 16),

            // Quick actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Quick Actions', style: AppTextStyles.heading4),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 90,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _QuickAction(
                    icon: Icons.search_rounded,
                    label: 'Search\nProducts',
                    color: AppColors.primaryGreen,
                    onTap: () => context.go('/search'),
                  ),
                  _QuickAction(
                    icon: Icons.shopping_basket_rounded,
                    label: 'Build\nBasket',
                    color: AppColors.deepBlue,
                    onTap: () => context.go('/basket'),
                  ),
                  _QuickAction(
                    icon: Icons.compare_arrows_rounded,
                    label: 'Compare\nPrices',
                    color: AppColors.promoOrange,
                    onTap: () {
                      if (basket.items.isNotEmpty) {
                        context.push('/comparison');
                      } else {
                        context.go('/search');
                      }
                    },
                  ),
                  _QuickAction(
                    icon: Icons.list_alt_rounded,
                    label: 'Shopping\nLists',
                    color: AppColors.infoBlue,
                    onTap: () => context.push('/lists'),
                  ),
                  _QuickAction(
                    icon: Icons.smart_toy_rounded,
                    label: 'AI\nSavings',
                    color: Color(0xFF7C3AED),
                    onTap: () => context.push('/savings-report'),
                  ),
                  _QuickAction(
                    icon: Icons.local_offer_rounded,
                    label: 'Today\'s\nDeals',
                    color: AppColors.alertRed,
                    onTap: () => context.go('/deals'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Trending deals
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Hot Deals', style: AppTextStyles.heading4),
                  TextButton(
                    onPressed: () => context.go('/deals'),
                    child: const Text('See all'),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: deals.length > 6 ? 6 : deals.length,
                itemBuilder: (context, index) {
                  final deal = deals[index];
                  return SbCard(
                    margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    padding: const EdgeInsets.all(12),
                    onTap: () => context.push('/product/${deal.productId}'),
                    child: SizedBox(
                      width: 160,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              StoreLogo(supermarket: deal.supermarket, size: 24),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  deal.supermarket.displayName,
                                  style: AppTextStyles.labelSmall,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            deal.productName,
                            style: AppTextStyles.labelLarge,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              Text(
                                CurrencyFormatter.format(deal.dealPrice),
                                style: AppTextStyles.priceSmall.copyWith(
                                  color: AppColors.savingsGreen,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                CurrencyFormatter.format(deal.originalPrice),
                                style: AppTextStyles.bodySmall.copyWith(
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // Browse by category
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Browse Categories', style: AppTextStyles.heading4),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.map((cat) {
                  return ActionChip(
                    label: Text(_capitalise(cat)),
                    avatar: Icon(_categoryIcon(cat), size: 18),
                    onPressed: () {
                      ref.read(selectedCategoryProvider.notifier).state = cat;
                      ref.read(searchQueryProvider.notifier).state = '';
                      context.go('/search');
                    },
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 32),
          ],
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

class _SavingsSummaryCard extends StatelessWidget {
  final dynamic basket;
  final WidgetRef ref;

  const _SavingsSummaryCard({required this.basket, required this.ref});

  @override
  Widget build(BuildContext context) {
    if (basket.items.isEmpty) {
      return SbCard(
        color: AppColors.primaryGreen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Start Saving Today',
              style: AppTextStyles.heading3.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              'Add items to your basket and compare prices across 6 UK supermarkets to find the cheapest option.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.go('/search'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryGreen,
              ),
              child: const Text('Start Shopping'),
            ),
          ],
        ),
      );
    }

    final comparison = ref.watch(basketComparisonProvider);
    return SbCard(
      color: AppColors.primaryGreen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Basket',
                style: AppTextStyles.heading4.copyWith(color: Colors.white),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${basket.itemCount} items',
                  style: AppTextStyles.labelMedium.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cheapest at',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    Text(
                      comparison.cheapestSingleStore.displayName,
                      style: AppTextStyles.heading3.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Best price',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  Text(
                    CurrencyFormatter.format(comparison.cheapestSingleTotal),
                    style: AppTextStyles.savingsLarge.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
          if (comparison.savingsVsAverage > 0) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Save ${CurrencyFormatter.format(comparison.savingsVsAverage)} vs average',
                style: AppTextStyles.labelMedium.copyWith(color: Colors.white),
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => context.push('/comparison'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryGreen,
              ),
              child: const Text('View Full Comparison'),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTextStyles.labelSmall,
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}
