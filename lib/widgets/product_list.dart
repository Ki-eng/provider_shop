import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider_shop/providers/shop_provider.dart';
import 'package:provider_shop/widgets/empty_state.dart';
import 'package:provider_shop/widgets/product_tile.dart';

class ProductList extends StatelessWidget {
  const ProductList({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<ShopProvider, bool>(
      (provider) => provider.isLoading,
    );
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Selecting only the list of IDs means the list rebuilds when the search
    // result changes, not when a quantity changes. Each ProductTile watches
    // its own product.
    return Selector<ShopProvider, List<int>>(
      selector: (_, provider) => provider.filteredProductIds,
      builder: (context, ids, _) {
        if (ids.isEmpty) {
          return const EmptyState(
            icon: Icons.search_off,
            title: 'No products found',
            message: 'Try a different search term.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          itemCount: ids.length,
          itemBuilder: (context, index) =>
              ProductTile(key: ValueKey(ids[index]), productId: ids[index]),
        );
      },
    );
  }
}
