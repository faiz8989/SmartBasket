import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/onboarding/onboarding_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/search/search_screen.dart';
import '../../screens/basket/basket_screen.dart';
import '../../screens/deals/deals_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/comparison/comparison_screen.dart';
import '../../screens/product_detail/product_detail_screen.dart';
import '../../screens/lists/saved_lists_screen.dart';
import '../../screens/lists/list_detail_screen.dart';
import '../../screens/premium/premium_screen.dart';
import '../../screens/profile/preferences_screen.dart';
import '../../screens/profile/notifications_screen.dart';
import '../../screens/search/barcode_scanner_screen.dart';
import '../../screens/home/widgets/savings_report_screen.dart';
import '../../shared_widgets/sb_bottom_nav.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const OnboardingScreen(),
    ),
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => SbBottomNav(child: child),
      routes: [
        GoRoute(
          path: '/home',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HomeScreen(),
          ),
        ),
        GoRoute(
          path: '/search',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: SearchScreen(),
          ),
        ),
        GoRoute(
          path: '/basket',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: BasketScreen(),
          ),
        ),
        GoRoute(
          path: '/deals',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: DealsScreen(),
          ),
        ),
        GoRoute(
          path: '/profile',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: ProfileScreen(),
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/comparison',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ComparisonScreen(),
    ),
    GoRoute(
      path: '/product/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => ProductDetailScreen(
        productId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/lists',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SavedListsScreen(),
    ),
    GoRoute(
      path: '/lists/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => ListDetailScreen(
        listId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/premium',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const PremiumScreen(),
    ),
    GoRoute(
      path: '/preferences',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const PreferencesScreen(),
    ),
    GoRoute(
      path: '/notifications',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/barcode',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const BarcodeScannerScreen(),
    ),
    GoRoute(
      path: '/savings-report',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SavingsReportScreen(),
    ),
  ],
);
