import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/supermarkets.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/deals/deals_provider.dart';
import '../../shared_widgets/sb_card.dart';
import '../../shared_widgets/sb_empty_state.dart';
import '../../shared_widgets/store_logo.dart';
import '../../shared_widgets/savings_badge.dart';

class DealsScreen extends ConsumerWidget {
  const DealsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deals = ref.watch(filteredDealsProvider);
    final selectedStore = ref.watch(selectedDealStoreProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deals & Offers'),
      ),
      body: Column(
        children: [
          // Store filter chips
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All Stores'),
                    selected: selectedStore == null,
                    onSelected: (_) {
                      ref.read(selectedDealStoreProvider.notifier).state = null;
                    },
                  ),
                ),
                ...Supermarket.values.map((store) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: StoreLogo(supermarket: store, size: 18),
                    label: Text(store.shortName),
                    selected: selectedStore == store,
                    onSelected: (selected) {
                      ref.read(selectedDealStoreProvider.notifier).state =
                          selected ? store : null;
                    },
                  ),
                )),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Deals list
          Expanded(
            child: deals.isEmpty
                ? const SbEmptyState(
                    icon: Icons.local_offer_outlined,
                    title: 'No deals found',
                    subtitle: 'Try selecting a different store or check back later',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    itemCount: deals.length,
                    itemBuilder: (context, index) {
                      final deal = deals[index];
                      return SbCard(
                        onTap: () => context.push('/product/${deal.productId}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                StoreLogo(supermarket: deal.supermarket, size: 32),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(deal.productName, style: AppTextStyles.labelLarge),
                                      Text(deal.supermarket.displayName, style: AppTextStyles.bodySmall),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.promoOrangeLight,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    deal.typeLabel,
                                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.promoOrange),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(deal.description, style: AppTextStyles.bodyMedium),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  CurrencyFormatter.format(deal.dealPrice),
                                  style: AppTextStyles.price.copyWith(color: AppColors.savingsGreen),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  CurrencyFormatter.format(deal.originalPrice),
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                                const Spacer(),
                                SavingsBadge(
                                  savings: deal.savingsAmount,
                                  showPercent: true,
                                  originalPrice: deal.originalPrice,
                                ),
                              ],
                            ),
                            if (!deal.isGenuineSaving && deal.warningMessage != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.alertRedLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.warning_amber_rounded,
                                        color: AppColors.alertRed, size: 16),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        deal.warningMessage!,
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.alertRed,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
