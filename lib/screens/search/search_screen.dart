import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/product.dart';
import '../../providers/basket/basket_provider.dart';
import '../../providers/prices/price_provider.dart';
import '../../providers/products/product_search_provider.dart';
import '../../shared_widgets/sb_empty_state.dart';
import '../../shared_widgets/store_logo.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    final initialQuery = ref.read(searchQueryProvider);
    _controller.text = initialQuery;
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(searchResultsProvider);
    final categories = ref.watch(categoriesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final query = ref.watch(searchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Products'),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              onChanged: (value) {
                ref.read(searchQueryProvider.notifier).state = value;
              },
              decoration: InputDecoration(
                hintText: 'Search for groceries...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _controller.clear();
                          ref.read(searchQueryProvider.notifier).state = '';
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Category chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: selectedCategory == null,
                    onSelected: (_) {
                      ref.read(selectedCategoryProvider.notifier).state = null;
                    },
                  ),
                ),
                ...categories.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(_capitalise(cat)),
                      selected: selectedCategory == cat,
                      onSelected: (selected) {
                        ref.read(selectedCategoryProvider.notifier).state =
                            selected ? cat : null;
                      },
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Results
          Expanded(
            child: query.isEmpty && selectedCategory == null
                ? _buildBrowsePrompt(context)
                : results.isEmpty
                    ? SbEmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No products found',
                        subtitle: 'Try a different search term or category',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          return _ProductSearchTile(product: results[index]);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrowsePrompt(BuildContext context) {
    final allProducts = ref.watch(allProductsProvider);
    // Show popular products
    final popular = allProducts.take(20).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('Popular Products', style: AppTextStyles.heading4),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: popular.length,
            itemBuilder: (context, index) {
              return _ProductSearchTile(product: popular[index]);
            },
          ),
        ),
      ],
    );
  }

  String _capitalise(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}

class _ProductSearchTile extends ConsumerWidget {
  final Product product;

  const _ProductSearchTile({required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cheapestPrice = ref.watch(cheapestPriceProvider(product.id));
    final cheapestStore = ref.watch(cheapestStoreProvider(product.id));
    final inBasket = ref.watch(basketProvider).items.any((i) => i.product.id == product.id);

    // Get price-per-unit from cheapest store
    final prices = ref.watch(productPricesProvider(product.id));
    final cheapestEntry = cheapestStore != null ? prices[cheapestStore] : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: inBasket ? AppColors.primaryGreen : AppColors.divider),
      ),
      child: ListTile(
        onTap: () => context.push('/product/${product.id}'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            _categoryIcon(product.category),
            color: AppColors.textSecondary,
          ),
        ),
        title: Text(product.name, style: AppTextStyles.labelLarge),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (product.brand != null)
                  Text('${product.brand} \u2022 ', style: AppTextStyles.bodySmall),
                Text(_capitalise(product.category), style: AppTextStyles.bodySmall),
                if (product.isOwnBrand) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.infoBlueLight,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('Own Brand', style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.infoBlue, fontSize: 9)),
                  ),
                ],
              ],
            ),
            if (cheapestEntry?.pricePerUnit != null)
              Text(
                '${cheapestEntry!.pricePerUnit!.toStringAsFixed(1)}p per 100${product.unit == 'litre' ? 'ml' : 'g'}',
                style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (cheapestPrice != null)
                  Text(
                    CurrencyFormatter.format(cheapestPrice),
                    style: AppTextStyles.priceSmall.copyWith(color: AppColors.savingsGreen),
                  ),
                if (cheapestStore != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StoreLogo(supermarket: cheapestStore, size: 14),
                      const SizedBox(width: 4),
                      Text(cheapestStore.shortName, style: AppTextStyles.labelSmall),
                    ],
                  ),
              ],
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(
                inBasket ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                color: inBasket ? AppColors.primaryGreen : AppColors.textSecondary,
              ),
              onPressed: () {
                if (!inBasket) {
                  HapticFeedback.lightImpact();
                  ref.read(basketProvider.notifier).addItem(product);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${product.name} added to basket'),
                      duration: const Duration(seconds: 1),
                      action: SnackBarAction(
                        label: 'VIEW',
                        onPressed: () => context.go('/basket'),
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  String _capitalise(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'dairy': return Icons.egg_alt_rounded;
      case 'bakery': return Icons.bakery_dining_rounded;
      case 'produce': return Icons.eco_rounded;
      case 'meat': return Icons.restaurant_rounded;
      case 'frozen': return Icons.ac_unit_rounded;
      case 'pantry': return Icons.kitchen_rounded;
      case 'drinks': return Icons.local_drink_rounded;
      case 'snacks': return Icons.cookie_rounded;
      case 'household': return Icons.cleaning_services_rounded;
      case 'baby': return Icons.child_care_rounded;
      case 'ready meals': return Icons.dinner_dining_rounded;
      case 'personal care': return Icons.face_rounded;
      default: return Icons.category_rounded;
    }
  }
}
