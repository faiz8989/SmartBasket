import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/user/preferences_provider.dart';
import '../../shared_widgets/sb_card.dart';
import '../../shared_widgets/sb_empty_state.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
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

            // Master toggle
            SbCard(
              child: SwitchListTile(
                title: Text('Enable Notifications', style: AppTextStyles.labelLarge),
                subtitle: Text(
                  'Get alerts for price drops and deals',
                  style: AppTextStyles.bodySmall,
                ),
                value: prefs.notificationsEnabled,
                onChanged: (val) {
                  ref.read(preferencesProvider.notifier).setNotificationsEnabled(val);
                },
                secondary: const Icon(Icons.notifications_active_rounded,
                    color: AppColors.primaryGreen),
                contentPadding: EdgeInsets.zero,
              ),
            ),

            const SizedBox(height: 24),

            if (prefs.notificationsEnabled) ...[
              // Notification types
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('Notification Types', style: AppTextStyles.heading4),
              ),
              const SizedBox(height: 8),

              _NotifToggle(
                icon: Icons.trending_down_rounded,
                title: 'Price Drop Alerts',
                subtitle: 'When items on your list drop in price',
                defaultValue: true,
              ),
              _NotifToggle(
                icon: Icons.local_offer_rounded,
                title: 'New Deals',
                subtitle: 'Daily digest of relevant promotions',
                defaultValue: true,
              ),
              _NotifToggle(
                icon: Icons.shopping_basket_rounded,
                title: 'Weekly Summary',
                subtitle: 'How much you saved this week',
                defaultValue: true,
              ),
              _NotifToggle(
                icon: Icons.lightbulb_rounded,
                title: 'Smart Tips',
                subtitle: 'Personalised money-saving suggestions',
                defaultValue: false,
              ),

              const SizedBox(height: 24),

              // Price alerts section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('Price Alerts', style: AppTextStyles.heading4),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Get notified when specific products drop below your target price',
                  style: AppTextStyles.bodySmall,
                ),
              ),
              const SizedBox(height: 12),

              const SbEmptyState(
                icon: Icons.add_alert_rounded,
                title: 'No price alerts yet',
                subtitle: 'Visit a product page and tap "Set Price Alert" to get started',
              ),
            ] else ...[
              const SbEmptyState(
                icon: Icons.notifications_off_rounded,
                title: 'Notifications disabled',
                subtitle: 'Enable notifications above to get price alerts and deal updates',
              ),
            ],

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _NotifToggle extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool defaultValue;

  const _NotifToggle({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.defaultValue,
  });

  @override
  State<_NotifToggle> createState() => _NotifToggleState();
}

class _NotifToggleState extends State<_NotifToggle> {
  late bool _enabled;

  @override
  void initState() {
    super.initState();
    _enabled = widget.defaultValue;
  }

  @override
  Widget build(BuildContext context) {
    return SbCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SwitchListTile(
        title: Text(widget.title, style: AppTextStyles.labelLarge),
        subtitle: Text(widget.subtitle, style: AppTextStyles.bodySmall),
        value: _enabled,
        onChanged: (val) => setState(() => _enabled = val),
        secondary: Icon(widget.icon, color: AppColors.textSecondary),
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}
