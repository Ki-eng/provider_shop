import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider_shop/providers/shop_provider.dart';
import 'package:provider_shop/screens/cart_screen.dart';
import 'package:provider_shop/screens/favorites_screen.dart';

/// Cart icon with a live item-count badge.
/// The Selector rebuilds ONLY when the total item count changes.
class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<ShopProvider, int>(
      selector: (_, provider) => provider.totalItems,
      builder: (context, count, _) {
        return IconButton(
          tooltip: 'Open cart',
          icon: Badge(
            label: Text('$count'),
            isLabelVisible: count > 0,
            child: const Icon(Icons.shopping_cart_outlined),
          ),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CartScreen()),
          ),
        );
      },
    );
  }
}

/// Heart icon with a badge showing how many favorites there are.
class FavoritesButton extends StatelessWidget {
  const FavoritesButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<ShopProvider, int>(
      selector: (_, provider) => provider.favoritesCount,
      builder: (context, count, _) {
        return IconButton(
          tooltip: 'Open favorites',
          icon: Badge(
            label: Text('$count'),
            isLabelVisible: count > 0,
            child: const Icon(Icons.favorite_border),
          ),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const FavoritesScreen()),
          ),
        );
      },
    );
  }
}
