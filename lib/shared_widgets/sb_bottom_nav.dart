import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/constants/app_colors.dart';
import '../providers/basket/basket_provider.dart';

class SbBottomNav extends ConsumerWidget {
  final Widget child;

  const SbBottomNav({super.key, required this.child});

  static const _tabs = [
    ('/home', Icons.home_rounded, 'Home'),
    ('/search', Icons.search_rounded, 'Search'),
    ('/basket', Icons.shopping_basket_rounded, 'Basket'),
    ('/deals', Icons.local_offer_rounded, 'Deals'),
    ('/profile', Icons.person_rounded, 'Profile'),
  ];

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    for (var i = 0; i < _tabs.length; i++) {
      if (location.startsWith(_tabs[i].$1)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = _currentIndex(context);
    final basket = ref.watch(basketProvider);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          context.go(_tabs[index].$1);
        },
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primaryGreen.withValues(alpha: 0.12),
        height: 65,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.primaryGreen),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.search_rounded),
            selectedIcon: Icon(Icons.search_rounded, color: AppColors.primaryGreen),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: basket.items.isNotEmpty,
              label: Text('${basket.itemCount}'),
              child: const Icon(Icons.shopping_basket_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: basket.items.isNotEmpty,
              label: Text('${basket.itemCount}'),
              child: const Icon(Icons.shopping_basket_rounded, color: AppColors.primaryGreen),
            ),
            label: 'Basket',
          ),
          const NavigationDestination(
            icon: Icon(Icons.local_offer_outlined),
            selectedIcon: Icon(Icons.local_offer_rounded, color: AppColors.primaryGreen),
            label: 'Deals',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: AppColors.primaryGreen),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
