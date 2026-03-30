import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../models/substitution.dart';
import '../../../shared_widgets/savings_badge.dart';

class SubstitutionCard extends StatelessWidget {
  final Substitution substitution;

  const SubstitutionCard({super.key, required this.substitution});

  @override
  Widget build(BuildContext context) {
    final config = _getConfig(substitution.reason);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: config.borderColor.withValues(alpha: 0.4)),
      ),
      child: InkWell(
        onTap: () => context.push('/product/${substitution.alternative.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type badge + savings
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: config.bgColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(config.icon, size: 14, color: config.iconColor),
                        const SizedBox(width: 5),
                        Text(
                          substitution.reasonLabel,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: config.iconColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  SavingsBadge(savings: substitution.savingsAmount),
                ],
              ),

              const SizedBox(height: 12),

              // From -> To
              Row(
                children: [
                  // Original product
                  Expanded(
                    child: _ProductMini(
                      name: substitution.original.name,
                      brand: substitution.original.brand,
                      isOriginal: true,
                    ),
                  ),

                  // Arrow
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: config.bgColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.arrow_forward_rounded, size: 16, color: config.iconColor),
                    ),
                  ),

                  // Alternative product
                  Expanded(
                    child: _ProductMini(
                      name: substitution.alternative.name,
                      brand: substitution.alternative.brand,
                      isOriginal: false,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Explanation
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb_outline_rounded, size: 16, color: AppColors.promoOrange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${substitution.explanation} \u2014 save ${CurrencyFormatter.format(substitution.savingsAmount)} (${substitution.savingsPercent.toStringAsFixed(0)}%)',
                        style: AppTextStyles.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _SubstitutionConfig _getConfig(SubstitutionReason reason) {
    switch (reason) {
      case SubstitutionReason.ownBrandAlternative:
        return const _SubstitutionConfig(
          icon: Icons.store_rounded,
          iconColor: AppColors.infoBlue,
          bgColor: AppColors.infoBlueLight,
          borderColor: AppColors.infoBlue,
        );
      case SubstitutionReason.betterValueSize:
        return const _SubstitutionConfig(
          icon: Icons.straighten_rounded,
          iconColor: AppColors.deepBlue,
          bgColor: Color(0xFFEDE7F6),
          borderColor: AppColors.deepBlue,
        );
      case SubstitutionReason.cheaperBrand:
        return const _SubstitutionConfig(
          icon: Icons.sell_rounded,
          iconColor: AppColors.savingsGreen,
          bgColor: AppColors.savingsGreenLight,
          borderColor: AppColors.savingsGreen,
        );
      case SubstitutionReason.healthierOption:
        return const _SubstitutionConfig(
          icon: Icons.favorite_rounded,
          iconColor: AppColors.alertRed,
          bgColor: AppColors.alertRedLight,
          borderColor: AppColors.alertRed,
        );
    }
  }
}

class _SubstitutionConfig {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final Color borderColor;

  const _SubstitutionConfig({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.borderColor,
  });
}

class _ProductMini extends StatelessWidget {
  final String name;
  final String? brand;
  final bool isOriginal;

  const _ProductMini({
    required this.name,
    this.brand,
    required this.isOriginal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isOriginal
            ? AppColors.surfaceVariant
            : AppColors.savingsGreenLight.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
        border: isOriginal
            ? null
            : Border.all(color: AppColors.savingsGreen.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isOriginal ? 'Current' : 'Switch to',
            style: AppTextStyles.labelSmall.copyWith(
              color: isOriginal ? AppColors.textTertiary : AppColors.savingsGreen,
              fontWeight: FontWeight.w700,
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            name,
            style: AppTextStyles.labelMedium.copyWith(fontSize: 11),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (brand != null)
            Text(brand!, style: AppTextStyles.labelSmall.copyWith(fontSize: 9)),
        ],
      ),
    );
  }
}
