import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider_shop/providers/shop_provider.dart';
import 'package:provider_shop/widgets/empty_state.dart';
import 'package:provider_shop/widgets/product_tile.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: Selector<ShopProvider, List<int>>(
        selector: (_, provider) => provider.favoriteProductIds,
        builder: (context, ids, _) {
          if (ids.isEmpty) {
            return const EmptyState(
              icon: Icons.favorite_border,
              title: 'No favorites yet',
              message: 'Tap the heart on any product to save it here.',
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: ids.length,
                itemBuilder: (context, index) => ProductTile(
                  key: ValueKey(ids[index]),
                  productId: ids[index],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
