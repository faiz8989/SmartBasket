import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/basket/basket_provider.dart';
import '../../providers/basket/basket_comparison_provider.dart';
import '../../providers/prices/price_provider.dart';
import '../../shared_widgets/sb_button.dart';
import '../../shared_widgets/sb_empty_state.dart';
import '../../shared_widgets/store_logo.dart';

class BasketScreen extends ConsumerWidget {
  const BasketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final basket = ref.watch(basketProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Basket'),
        actions: [
          if (basket.items.isNotEmpty)
            TextButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Clear Basket'),
                    content: const Text('Remove all items from your basket?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          ref.read(basketProvider.notifier).clearBasket();
                          Navigator.pop(ctx);
                        },
                        child: const Text('Clear', style: TextStyle(color: AppColors.alertRed)),
                      ),
                    ],
                  ),
                );
              },
              child: Text('Clear', style: TextStyle(color: AppColors.alertRed)),
            ),
        ],
      ),
      body: basket.items.isEmpty
          ? SbEmptyState(
              icon: Icons.shopping_basket_outlined,
              title: 'Your basket is empty',
              subtitle: 'Search for products and add them to compare prices across supermarkets',
              action: SbButton(
                label: 'Browse Products',
                icon: Icons.search_rounded,
                onPressed: () => context.go('/search'),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: basket.items.length,
                    itemBuilder: (context, index) {
                      final item = basket.items[index];
                      final cheapestPrice = ref.watch(cheapestPriceProvider(item.product.id));
                      final cheapestStore = ref.watch(cheapestStoreProvider(item.product.id));

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              // Product info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    GestureDetector(
                                      onTap: () => context.push('/product/${item.product.id}'),
                                      child: Text(item.product.name, style: AppTextStyles.labelLarge),
                                    ),
                                    const SizedBox(height: 4),
                                    if (cheapestPrice != null && cheapestStore != null)
                                      Row(
                                        children: [
                                          Text(
                                            'From ${CurrencyFormatter.format(cheapestPrice)}',
                                            style: AppTextStyles.bodySmall.copyWith(
                                              color: AppColors.savingsGreen,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          StoreLogo(supermarket: cheapestStore, size: 14),
                                        ],
                                      ),
                                  ],
                                ),
                              ),

                              // Quantity stepper
                              Container(
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove, size: 18),
                                      onPressed: () {
                                        ref.read(basketProvider.notifier)
                                            .updateQuantity(item.product.id, item.quantity - 1);
                                      },
                                      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                      padding: EdgeInsets.zero,
                                    ),
                                    SizedBox(
                                      width: 28,
                                      child: Text(
                                        '${item.quantity}',
                                        style: AppTextStyles.labelLarge,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add, size: 18),
                                      onPressed: () {
                                        ref.read(basketProvider.notifier)
                                            .updateQuantity(item.product.id, item.quantity + 1);
                                      },
                                      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                      padding: EdgeInsets.zero,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 4),

                              // Delete button
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded,
                                    color: AppColors.alertRed, size: 20),
                                onPressed: () {
                                  ref.read(basketProvider.notifier).removeItem(item.product.id);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Bottom summary
                _BasketSummary(),
              ],
            ),
    );
  }
}

class _BasketSummary extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final basket = ref.watch(basketProvider);
    final comparison = ref.watch(basketComparisonProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${basket.itemCount} items', style: AppTextStyles.bodySmall),
                    Row(
                      children: [
                        Text('Best: ', style: AppTextStyles.bodyMedium),
                        Text(
                          CurrencyFormatter.format(comparison.cheapestSingleTotal),
                          style: AppTextStyles.price.copyWith(color: AppColors.savingsGreen),
                        ),
                        const SizedBox(width: 6),
                        Text('at ${comparison.cheapestSingleStore.displayName}',
                            style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ],
                ),
                SbButton(
                  label: 'Compare',
                  icon: Icons.compare_arrows_rounded,
                  onPressed: () => context.push('/comparison'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
