import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../core/utils/currency_formatter.dart';

class AnimatedSavingsCounter extends StatelessWidget {
  final double savings;
  final Duration duration;
  final TextStyle? style;

  const AnimatedSavingsCounter({
    super.key,
    required this.savings,
    this.duration = const Duration(milliseconds: 1200),
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: savings),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Text(
          CurrencyFormatter.format(value),
          style: style ?? AppTextStyles.savingsLarge,
        );
      },
    );
  }
}

class AnimatedSavingsBanner extends StatelessWidget {
  final double savings;

  const AnimatedSavingsBanner({super.key, required this.savings});

  @override
  Widget build(BuildContext context) {
    if (savings <= 0) return const SizedBox.shrink();

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        color: AppColors.savingsGreenLight,
        child: Row(
          children: [
            const Icon(Icons.savings_rounded, color: AppColors.savingsGreen),
            const SizedBox(width: 12),
            Expanded(
              child: Row(
                children: [
                  Text(
                    'You could save up to ',
                    style: AppTextStyles.labelLarge.copyWith(color: AppColors.savingsGreen),
                  ),
                  AnimatedSavingsCounter(
                    savings: savings,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.savingsGreen,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '!',
                    style: AppTextStyles.labelLarge.copyWith(color: AppColors.savingsGreen),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
