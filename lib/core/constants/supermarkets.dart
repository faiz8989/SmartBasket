import 'package:flutter/material.dart';
import 'app_colors.dart';

enum Supermarket {
  tesco(
    displayName: 'Tesco',
    color: AppColors.tesco,
    shortName: 'Tesco',
  ),
  asda(
    displayName: 'Asda',
    color: AppColors.asda,
    shortName: 'Asda',
  ),
  sainsburys(
    displayName: "Sainsbury's",
    color: AppColors.sainsburys,
    shortName: "Sains.",
  ),
  aldi(
    displayName: 'Aldi',
    color: AppColors.aldi,
    shortName: 'Aldi',
  ),
  lidl(
    displayName: 'Lidl',
    color: AppColors.lidl,
    shortName: 'Lidl',
  ),
  morrisons(
    displayName: 'Morrisons',
    color: AppColors.morrisons,
    shortName: 'Morris.',
  );

  final String displayName;
  final Color color;
  final String shortName;

  const Supermarket({
    required this.displayName,
    required this.color,
    required this.shortName,
  });

  String get initial => displayName[0];

  IconData get icon {
    switch (this) {
      case Supermarket.tesco:
        return Icons.store;
      case Supermarket.asda:
        return Icons.shopping_cart;
      case Supermarket.sainsburys:
        return Icons.storefront;
      case Supermarket.aldi:
        return Icons.shopping_bag;
      case Supermarket.lidl:
        return Icons.local_grocery_store;
      case Supermarket.morrisons:
        return Icons.store_mall_directory;
    }
  }
}
