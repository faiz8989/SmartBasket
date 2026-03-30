import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../core/utils/currency_formatter.dart';

class PriceTag extends StatelessWidget {
  final double price;
  final double? originalPrice;
  final bool large;
  final bool showCurrency;

  const PriceTag({
    super.key,
    required this.price,
    this.originalPrice,
    this.large = false,
    this.showCurrency = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDiscounted = originalPrice != null && originalPrice! > price;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          CurrencyFormatter.format(price),
          style: large
              ? AppTextStyles.price.copyWith(
                  color: isDiscounted ? AppColors.savingsGreen : null,
                )
              : AppTextStyles.priceSmall.copyWith(
                  color: isDiscounted ? AppColors.savingsGreen : null,
                ),
        ),
        if (isDiscounted) ...[
          const SizedBox(width: 6),
          Text(
            CurrencyFormatter.format(originalPrice!),
            style: (large ? AppTextStyles.bodyMedium : AppTextStyles.bodySmall)
                .copyWith(
              decoration: TextDecoration.lineThrough,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ],
    );
  }
}
