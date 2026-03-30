import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../shared_widgets/sb_card.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartBasket Premium'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),

            // Premium hero
            SbCard(
              color: AppColors.deepBlue,
              child: Column(
                children: [
                  const Icon(Icons.workspace_premium_rounded, color: Colors.amber, size: 56),
                  const SizedBox(height: 12),
                  Text(
                    'Unlock SmartBasket Premium',
                    style: AppTextStyles.heading2.copyWith(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Save even more with unlimited comparisons, AI-powered savings, and advanced features.',
                    style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Feature comparison
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Free vs Premium', style: AppTextStyles.heading3),
            ),
            const SizedBox(height: 12),

            _FeatureRow('Basket comparison', 'Up to 10 items', 'Unlimited'),
            _FeatureRow('Saved lists', '3 lists', 'Unlimited'),
            _FeatureRow('Price history', '7 days', '90 days'),
            _FeatureRow('Store rankings', true, true),
            _FeatureRow('Mixed basket strategy', false, true),
            _FeatureRow('AI savings assistant', false, true),
            _FeatureRow('Smart substitutions', false, true),
            _FeatureRow('Price alerts', false, true),
            _FeatureRow('Family sharing', false, true),
            _FeatureRow('Ad-free experience', false, true),

            const SizedBox(height: 24),

            // Pricing cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Choose Your Plan', style: AppTextStyles.heading3),
            ),
            const SizedBox(height: 12),

            SbCard(
              border: Border.all(color: AppColors.primaryGreen, width: 2),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.savingsGreenLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('BEST VALUE', style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.savingsGreen, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 12),
                  Text('Annual', style: AppTextStyles.heading4),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('\u00A32.49', style: AppTextStyles.savingsLarge.copyWith(
                        color: AppColors.primaryGreen, fontSize: 32)),
                      Text('/month', style: AppTextStyles.bodySmall),
                    ],
                  ),
                  Text('Billed \u00A329.99/year', style: AppTextStyles.bodySmall),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {},
                      child: const Text('Start 7-Day Free Trial'),
                    ),
                  ),
                ],
              ),
            ),

            SbCard(
              child: Column(
                children: [
                  Text('Monthly', style: AppTextStyles.heading4),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('\u00A33.99', style: AppTextStyles.price.copyWith(fontSize: 28)),
                      Text('/month', style: AppTextStyles.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {},
                      child: const Text('Subscribe Monthly'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Cancel anytime. No questions asked.',
                style: AppTextStyles.bodySmall,
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String feature;
  final dynamic freeValue;
  final dynamic premiumValue;

  const _FeatureRow(this.feature, this.freeValue, this.premiumValue);

  @override
  Widget build(BuildContext context) {
    return SbCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(feature, style: AppTextStyles.bodyMedium),
          ),
          Expanded(
            flex: 2,
            child: Center(
              child: freeValue is bool
                  ? Icon(
                      freeValue ? Icons.check_rounded : Icons.close_rounded,
                      color: freeValue ? AppColors.savingsGreen : AppColors.textTertiary,
                      size: 20,
                    )
                  : Text(freeValue.toString(), style: AppTextStyles.bodySmall),
            ),
          ),
          Expanded(
            flex: 2,
            child: Center(
              child: premiumValue is bool
                  ? Icon(
                      premiumValue ? Icons.check_rounded : Icons.close_rounded,
                      color: premiumValue ? AppColors.savingsGreen : AppColors.textTertiary,
                      size: 20,
                    )
                  : Text(
                      premiumValue.toString(),
                      style: AppTextStyles.labelMedium.copyWith(color: AppColors.primaryGreen),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
