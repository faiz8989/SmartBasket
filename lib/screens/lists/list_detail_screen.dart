import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/basket/basket_provider.dart';
import '../../providers/lists/shopping_lists_provider.dart';
import '../../shared_widgets/sb_button.dart';
import '../../shared_widgets/sb_empty_state.dart';

class ListDetailScreen extends ConsumerWidget {
  final String listId;

  const ListDetailScreen({super.key, required this.listId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(shoppingListsProvider);
    final list = lists.where((l) => l.id == listId).firstOrNull;

    if (list == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('List not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(list.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (list.items.isNotEmpty)
            TextButton.icon(
              onPressed: () {
                for (final item in list.items) {
                  ref.read(basketProvider.notifier).addItem(item.product, quantity: item.quantity);
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${list.items.length} items added to basket'),
                    action: SnackBarAction(
                      label: 'VIEW',
                      onPressed: () => context.go('/basket'),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.add_shopping_cart_rounded),
              label: const Text('Add to Basket'),
            ),
        ],
      ),
      body: list.items.isEmpty
          ? SbEmptyState(
              icon: Icons.playlist_add_rounded,
              title: 'Empty list',
              subtitle: 'Search for products and add them to this list',
              action: SbButton(
                label: 'Search Products',
                icon: Icons.search_rounded,
                onPressed: () => context.go('/search'),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: list.items.length,
              itemBuilder: (context, index) {
                final item = list.items[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: ListTile(
                    title: Text(item.product.name, style: AppTextStyles.labelLarge),
                    subtitle: Text('Qty: ${item.quantity}', style: AppTextStyles.bodySmall),
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: AppColors.alertRed),
                      onPressed: () {
                        ref.read(shoppingListsProvider.notifier)
                            .removeItemFromList(listId, item.product.id);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
