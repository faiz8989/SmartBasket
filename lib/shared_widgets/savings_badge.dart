import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../core/utils/currency_formatter.dart';

class SavingsBadge extends StatelessWidget {
  final double savings;
  final bool showPercent;
  final double? originalPrice;

  const SavingsBadge({
    super.key,
    required this.savings,
    this.showPercent = false,
    this.originalPrice,
  });

  @override
  Widget build(BuildContext context) {
    if (savings <= 0) return const SizedBox.shrink();

    String text;
    if (showPercent && originalPrice != null && originalPrice! > 0) {
      text = CurrencyFormatter.formatPercentSavings(originalPrice!, originalPrice! - savings);
    } else {
      text = CurrencyFormatter.formatSavings(savings);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.savingsGreenLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: AppTextStyles.labelMedium.copyWith(
          color: AppColors.savingsGreen,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
