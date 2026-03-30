import 'package:flutter/material.dart';
import '../core/constants/app_text_styles.dart';
import '../core/constants/supermarkets.dart';

class StoreLogo extends StatelessWidget {
  final Supermarket supermarket;
  final double size;
  final bool showLabel;

  const StoreLogo({
    super.key,
    required this.supermarket,
    this.size = 36,
    this.showLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    final logo = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: supermarket.color,
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: Center(
        child: Text(
          supermarket.initial,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.45,
          ),
        ),
      ),
    );

    if (!showLabel) return logo;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        logo,
        const SizedBox(height: 4),
        Text(
          supermarket.shortName,
          style: AppTextStyles.labelSmall,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
