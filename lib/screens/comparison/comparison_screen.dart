import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/supermarkets.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/basket/basket_comparison_provider.dart';
import '../../models/comparison_result.dart';
import '../../shared_widgets/sb_card.dart';
import '../../shared_widgets/store_logo.dart';
import '../../shared_widgets/savings_badge.dart';
import '../../shared_widgets/animated_savings_counter.dart';
import 'widgets/substitution_card.dart';

class ComparisonScreen extends ConsumerWidget {
  const ComparisonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(basketComparisonProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Price Comparison'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: result.items.isEmpty
          ? const Center(child: Text('No items to compare'))
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top savings banner (animated)
                  if (result.savingsVsMostExpensive > 0)
                    AnimatedSavingsBanner(savings: result.savingsVsMostExpensive),

                  const SizedBox(height: 16),

                  // Store rankings
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Store Rankings', style: AppTextStyles.heading3),
                  ),
                  const SizedBox(height: 8),
                  ...result.storeBreakdowns.map((bd) => TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(milliseconds: 300 + (bd.rank * 100)),
                    curve: Curves.easeOut,
                    builder: (context, value, child) => Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 20 * (1 - value)),
                        child: child,
                      ),
                    ),
                    child: _StoreRankCard(
                      breakdown: bd,
                      isCheapest: bd.rank == 1,
                    ),
                  )),

                  const SizedBox(height: 24),

                  // Mixed strategy
                  if (result.isMixedBetter) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text('Smart Split Strategy', style: AppTextStyles.heading3),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Save more by shopping at multiple stores',
                        style: AppTextStyles.bodySmall,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _MixedStrategyCard(result: result),
                    const SizedBox(height: 24),
                  ],

                  // Per-item price table
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Price Breakdown', style: AppTextStyles.heading3),
                  ),
                  const SizedBox(height: 8),
                  _PriceBreakdownTable(result: result),

                  const SizedBox(height: 24),

                  // Substitution suggestions
                  if (result.suggestedSubstitutions.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text('Save Even More', style: AppTextStyles.heading3),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Switch to these alternatives for extra savings',
                        style: AppTextStyles.bodySmall,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...result.suggestedSubstitutions.take(5).map(
                      (sub) => SubstitutionCard(substitution: sub),
                    ),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }
}

class _StoreRankCard extends StatelessWidget {
  final StoreBreakdown breakdown;
  final bool isCheapest;

  const _StoreRankCard({required this.breakdown, required this.isCheapest});

  @override
  Widget build(BuildContext context) {
    return SbCard(
      border: isCheapest ? Border.all(color: AppColors.savingsGreen, width: 2) : null,
      child: Row(
        children: [
          // Rank
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isCheapest ? AppColors.savingsGreen : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '#${breakdown.rank}',
                style: AppTextStyles.labelLarge.copyWith(
                  color: isCheapest ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Store logo + name
          StoreLogo(supermarket: breakdown.supermarket, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(breakdown.supermarket.displayName, style: AppTextStyles.labelLarge),
                if (breakdown.missingItems.isNotEmpty)
                  Text(
                    '${breakdown.missingItems.length} items unavailable',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.promoOrange),
                  ),
              ],
            ),
          ),

          // Total
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.format(breakdown.total),
                style: AppTextStyles.price.copyWith(
                  color: isCheapest ? AppColors.savingsGreen : AppColors.textPrimary,
                ),
              ),
              if (isCheapest)
                Text('CHEAPEST', style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.savingsGreen, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MixedStrategyCard extends StatelessWidget {
  final ComparisonResult result;

  const _MixedStrategyCard({required this.result});

  @override
  Widget build(BuildContext context) {
    // Group items by store
    final storeGroups = <Supermarket, List<MixedBasketItem>>{};
    for (final item in result.mixedStrategy) {
      storeGroups.putIfAbsent(item.cheapestStore, () => []).add(item);
    }

    final savings = result.cheapestSingleTotal - result.mixedTotal;

    return SbCard(
      border: Border.all(color: AppColors.deepBlue, width: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Mixed Basket', style: AppTextStyles.heading4.copyWith(color: AppColors.deepBlue)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    CurrencyFormatter.format(result.mixedTotal),
                    style: AppTextStyles.price.copyWith(color: AppColors.deepBlue),
                  ),
                  SavingsBadge(savings: savings),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Shop at ${storeGroups.length} stores:',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 8),
          ...storeGroups.entries.map((entry) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StoreLogo(supermarket: entry.key, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${entry.key.displayName} (${entry.value.length} items)',
                        style: AppTextStyles.labelMedium,
                      ),
                      Text(
                        entry.value.map((i) => i.item.product.name).join(', '),
                        style: AppTextStyles.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

class _PriceBreakdownTable extends StatelessWidget {
  final ComparisonResult result;

  const _PriceBreakdownTable({required this.result});

  @override
  Widget build(BuildContext context) {
    return SbCard(
      padding: const EdgeInsets.all(0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 16,
          horizontalMargin: 16,
          headingRowColor: WidgetStateProperty.all(AppColors.surfaceVariant),
          columns: [
            const DataColumn(label: Text('Product')),
            ...result.storeBreakdowns.take(6).map((bd) => DataColumn(
              label: StoreLogo(supermarket: bd.supermarket, size: 24),
            )),
          ],
          rows: result.items.map((item) {
            // Find cheapest price for this item
            double? cheapest;
            for (final bd in result.storeBreakdowns) {
              final price = bd.itemPrices[item.product.id];
              if (price != null && (cheapest == null || price < cheapest)) {
                cheapest = price;
              }
            }

            return DataRow(
              cells: [
                DataCell(
                  SizedBox(
                    width: 120,
                    child: Text(
                      '${item.product.name} x${item.quantity}',
                      style: AppTextStyles.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                ...result.storeBreakdowns.take(6).map((bd) {
                  final price = bd.itemPrices[item.product.id];
                  final isCheap = price != null && price == cheapest;
                  return DataCell(
                    Text(
                      price != null ? CurrencyFormatter.format(price * item.quantity) : 'N/A',
                      style: AppTextStyles.priceSmall.copyWith(
                        color: isCheap ? AppColors.savingsGreen : AppColors.textPrimary,
                        fontWeight: isCheap ? FontWeight.w800 : FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  );
                }),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
