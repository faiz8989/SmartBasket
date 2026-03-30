import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/user/theme_provider.dart';
import '../../shared_widgets/sb_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),

            // Profile card
            SbCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primaryGreen.withValues(alpha: 0.1),
                    child: const Icon(Icons.person_rounded, size: 32, color: AppColors.primaryGreen),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Guest User', style: AppTextStyles.heading4),
                        Text('Sign in to sync your data', style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sign in coming in the next update!')),
                      );
                    },
                    child: const Text('Sign In'),
                  ),
                ],
              ),
            ),

            // Premium card
            SbCard(
              color: AppColors.deepBlue,
              onTap: () => context.push('/premium'),
              child: Row(
                children: [
                  const Icon(Icons.workspace_premium_rounded, color: Colors.amber, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Upgrade to Premium',
                            style: AppTextStyles.labelLarge.copyWith(color: Colors.white)),
                        Text('Unlock unlimited comparisons, AI savings & more',
                            style: AppTextStyles.bodySmall.copyWith(color: Colors.white70)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white),
                ],
              ),
            ),

            // AI Savings Report
            SbCard(
              onTap: () => context.push('/savings-report'),
              border: Border.all(color: AppColors.savingsGreen),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.savingsGreenLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.smart_toy_rounded, color: AppColors.savingsGreen, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('AI Savings Report', style: AppTextStyles.labelLarge),
                        Text('Get personalised tips to save more', style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Settings section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Settings', style: AppTextStyles.heading4),
              ),
            ),
            const SizedBox(height: 8),

            _SettingsTile(
              icon: Icons.tune_rounded,
              title: 'Preferences',
              subtitle: 'Budget, dietary, and shopping preferences',
              onTap: () => context.push('/preferences'),
            ),
            _SettingsTile(
              icon: Icons.notifications_outlined,
              title: 'Notifications',
              subtitle: 'Price alerts and deal notifications',
              onTap: () => context.push('/notifications'),
            ),
            _SettingsTile(
              icon: Icons.list_alt_rounded,
              title: 'Shopping Lists',
              subtitle: 'Manage your saved lists',
              onTap: () => context.push('/lists'),
            ),
            _SettingsTile(
              icon: Icons.qr_code_scanner_rounded,
              title: 'Barcode Scanner',
              subtitle: 'Scan products to compare prices',
              onTap: () => context.push('/barcode'),
            ),
            _SettingsTile(
              icon: Icons.info_outline_rounded,
              title: 'About SmartBasket',
              subtitle: 'Version 1.0.0',
              onTap: () => _showAboutDialog(context),
            ),
            _SettingsTile(
              icon: Icons.star_outline_rounded,
              title: 'Rate the App',
              subtitle: 'Help us improve',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('App store rating coming soon!')),
                );
              },
            ),
            _SettingsTile(
              icon: Icons.help_outline_rounded,
              title: 'Help & Support',
              subtitle: 'FAQs and contact us',
              onTap: () => _showHelpSheet(context),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'SmartBasket',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.primaryGreen,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.shopping_basket_rounded, color: Colors.white, size: 28),
      ),
      children: [
        const Text(
          'SmartBasket helps you compare grocery prices across UK supermarkets '
          'to find the best deals and save money on your weekly shop.',
        ),
        const SizedBox(height: 12),
        const Text(
          'Compare prices at Tesco, Asda, Sainsbury\'s, Aldi, Lidl, and Morrisons.',
        ),
      ],
    );
  }

  void _showHelpSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Help & Support', style: AppTextStyles.heading3),
            const SizedBox(height: 16),
            _HelpItem(Icons.question_answer_rounded, 'FAQs',
                'Common questions about using SmartBasket'),
            _HelpItem(Icons.email_rounded, 'Contact Us',
                'support@smartbasket.app'),
            _HelpItem(Icons.privacy_tip_rounded, 'Privacy Policy',
                'How we handle your data'),
            _HelpItem(Icons.description_rounded, 'Terms of Service',
                'Our terms and conditions'),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _HelpItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _HelpItem(this.icon, this.title, this.subtitle);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryGreen),
      title: Text(title, style: AppTextStyles.labelLarge),
      subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
      contentPadding: EdgeInsets.zero,
      onTap: () {},
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SbCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.textSecondary, size: 22),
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
          const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
        ],
      ),
    );
  }
}
