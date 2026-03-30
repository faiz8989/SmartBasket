import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/supermarkets.dart';
import '../../providers/user/preferences_provider.dart';
import '../../providers/user/theme_provider.dart';
import '../../shared_widgets/sb_card.dart';
import '../../shared_widgets/store_logo.dart';

class PreferencesScreen extends ConsumerWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Preferences'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // Appearance
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Appearance', style: AppTextStyles.heading4),
            ),
            const SizedBox(height: 8),
            SbCard(
              child: SwitchListTile(
                title: Text('Dark Mode', style: AppTextStyles.labelLarge),
                subtitle: Text(
                  isDark ? 'Dark theme active' : 'Light theme active',
                  style: AppTextStyles.bodySmall,
                ),
                value: isDark,
                onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
                secondary: Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  color: isDark ? Colors.amber : AppColors.promoOrange,
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),

            const SizedBox(height: 24),

            // Shopping mode
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Shopping Mode', style: AppTextStyles.heading4),
            ),
            const SizedBox(height: 8),
            _ModeCard(
              icon: Icons.savings_rounded,
              title: 'Budget Mode',
              subtitle: 'Prioritise cheapest options',
              isSelected: prefs.shoppingMode == 'budget',
              color: AppColors.savingsGreen,
              onTap: () => ref.read(preferencesProvider.notifier).setShoppingMode('budget'),
            ),
            _ModeCard(
              icon: Icons.favorite_rounded,
              title: 'Healthy Mode',
              subtitle: 'Prioritise healthier alternatives',
              isSelected: prefs.shoppingMode == 'healthy',
              color: AppColors.alertRed,
              onTap: () => ref.read(preferencesProvider.notifier).setShoppingMode('healthy'),
            ),
            _ModeCard(
              icon: Icons.family_restroom_rounded,
              title: 'Family Mode',
              subtitle: 'Larger quantities, family-friendly options',
              isSelected: prefs.shoppingMode == 'family',
              color: AppColors.infoBlue,
              onTap: () => ref.read(preferencesProvider.notifier).setShoppingMode('family'),
            ),

            const SizedBox(height: 24),

            // Dietary filters
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Dietary Preferences', style: AppTextStyles.heading4),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Filter products and get tailored suggestions',
                style: AppTextStyles.bodySmall,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  'vegetarian', 'vegan', 'halal', 'kosher',
                  'gluten-free', 'dairy-free', 'nut-free', 'organic',
                ].map((filter) {
                  final isSelected = prefs.dietaryFilters.contains(filter);
                  return FilterChip(
                    label: Text(_capitalise(filter)),
                    selected: isSelected,
                    onSelected: (_) {
                      ref.read(preferencesProvider.notifier).toggleDietaryFilter(filter);
                    },
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // Preferred stores
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Preferred Stores', style: AppTextStyles.heading4),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Only compare prices at stores you shop at',
                style: AppTextStyles.bodySmall,
              ),
            ),
            const SizedBox(height: 12),
            SbCard(
              child: Column(
                children: Supermarket.values.map((store) {
                  final isEnabled = prefs.enabledStores.contains(store);
                  return SwitchListTile(
                    title: Row(
                      children: [
                        StoreLogo(supermarket: store, size: 24),
                        const SizedBox(width: 12),
                        Text(store.displayName, style: AppTextStyles.labelLarge),
                      ],
                    ),
                    value: isEnabled,
                    onChanged: (_) {
                      ref.read(preferencesProvider.notifier).toggleStore(store);
                    },
                    contentPadding: EdgeInsets.zero,
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  String _capitalise(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}

class _ModeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SbCard(
      border: isSelected ? Border.all(color: color, width: 2) : null,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelLarge),
                Text(subtitle, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          if (isSelected)
            const Icon(Icons.check_circle_rounded, color: AppColors.savingsGreen),
        ],
      ),
    );
  }
}
