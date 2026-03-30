import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../providers/basket/basket_provider.dart';
import '../../../providers/basket/basket_comparison_provider.dart';
import '../../../shared_widgets/sb_card.dart';
import '../../../shared_widgets/sb_empty_state.dart';
import '../../../shared_widgets/animated_savings_counter.dart';
import '../../../shared_widgets/store_logo.dart';

class SavingsReportScreen extends ConsumerWidget {
  const SavingsReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final basket = ref.watch(basketProvider);

    if (basket.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('AI Savings Report')),
        body: const SbEmptyState(
          icon: Icons.smart_toy_rounded,
          title: 'No basket to analyse',
          subtitle: 'Add items to your basket to get personalised savings tips',
        ),
      );
    }

    final result = ref.watch(basketComparisonProvider);
    final totalSubSavings = result.suggestedSubstitutions.fold<double>(
      0, (sum, s) => sum + s.savingsAmount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Savings Report'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary hero
            SbCard(
              color: AppColors.primaryGreen,
              child: Column(
                children: [
                  const Icon(Icons.smart_toy_rounded, color: Colors.white, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    'Your Savings Potential',
                    style: AppTextStyles.heading3.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  AnimatedSavingsCounter(
                    savings: result.savingsVsMostExpensive + totalSubSavings,
                    style: AppTextStyles.heading1.copyWith(
                      color: Colors.white,
                      fontSize: 36,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'total potential savings on ${basket.itemCount} items',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Tip 1: Cheapest store
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Recommendations', style: AppTextStyles.heading4),
            ),
            const SizedBox(height: 8),

            _TipCard(
              icon: Icons.store_rounded,
              iconColor: AppColors.primaryGreen,
              title: 'Shop at ${result.cheapestSingleStore.displayName}',
              subtitle: 'Your basket is cheapest here at ${CurrencyFormatter.format(result.cheapestSingleTotal)}',
              savings: result.savingsVsAverage,
              trailing: StoreLogo(supermarket: result.cheapestSingleStore, size: 32),
            ),

            // Tip 2: Mixed strategy
            if (result.isMixedBetter)
              _TipCard(
                icon: Icons.alt_route_rounded,
                iconColor: AppColors.deepBlue,
                title: 'Split across stores',
                subtitle: 'Shop at ${result.mixedStrategy.map((m) => m.cheapestStore.displayName).toSet().join(", ")} for the best price on each item',
                savings: result.cheapestSingleTotal - result.mixedTotal,
              ),

            // Tip 3: Substitutions
            if (result.suggestedSubstitutions.isNotEmpty) ...[
              _TipCard(
                icon: Icons.swap_horiz_rounded,
                iconColor: AppColors.infoBlue,
                title: 'Switch to cheaper alternatives',
                subtitle: '${result.suggestedSubstitutions.length} products have cheaper own-brand or alternative options',
                savings: totalSubSavings,
              ),
              // Top 3 substitutions
              ...result.suggestedSubstitutions.take(3).map((sub) => SbCard(
                padding: const EdgeInsets.all(12),
                onTap: () => context.push('/product/${sub.alternative.id}'),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.savingsGreenLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_forward_rounded,
                          color: AppColors.savingsGreen, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${sub.original.name} \u2192 ${sub.alternative.name}',
                            style: AppTextStyles.labelMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(sub.reasonLabel, style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ),
                    Text(
                      '-${CurrencyFormatter.format(sub.savingsAmount)}',
                      style: AppTextStyles.priceSmall.copyWith(color: AppColors.savingsGreen),
                    ),
                  ],
                ),
              )),
            ],

            // Tip 4: Overpriced items
            _TipCard(
              icon: Icons.warning_amber_rounded,
              iconColor: AppColors.promoOrange,
              title: 'Watch for overpriced items',
              subtitle: 'Always check the price per unit — larger packs are not always cheaper',
              savings: null,
            ),

            // Tip 5: Deals
            _TipCard(
              icon: Icons.local_offer_rounded,
              iconColor: AppColors.alertRed,
              title: 'Check active deals',
              subtitle: 'Some items in your basket may have active promotions right now',
              savings: null,
              onTap: () => context.go('/deals'),
            ),

            const SizedBox(height: 24),

            // Weekly summary
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Weekly Summary', style: AppTextStyles.heading4),
            ),
            const SizedBox(height: 8),
            SbCard(
              child: Column(
                children: [
                  _SummaryRow('Basket items', '${basket.itemCount}'),
                  const Divider(),
                  _SummaryRow('Most expensive store', CurrencyFormatter.format(
                    result.storeBreakdowns.isNotEmpty ? result.storeBreakdowns.last.total : 0)),
                  const Divider(),
                  _SummaryRow('Cheapest store', CurrencyFormatter.format(result.cheapestSingleTotal)),
                  const Divider(),
                  _SummaryRow('You save', CurrencyFormatter.format(result.savingsVsMostExpensive),
                    valueColor: AppColors.savingsGreen),
                  if (totalSubSavings > 0) ...[
                    const Divider(),
                    _SummaryRow('Extra via substitutions', CurrencyFormatter.format(totalSubSavings),
                      valueColor: AppColors.savingsGreen),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final double? savings;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _TipCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.savings,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SbCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelLarge),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyles.bodySmall),
                if (savings != null && savings! > 0) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.savingsGreenLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Save ${CurrencyFormatter.format(savings!)}',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.savingsGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SummaryRow(this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium),
          Text(value, style: AppTextStyles.labelLarge.copyWith(
            color: valueColor,
          )),
        ],
      ),
    );
  }
}
