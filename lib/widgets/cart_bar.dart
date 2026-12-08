import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider_shop/providers/shop_provider.dart';
import 'package:provider_shop/screens/cart_screen.dart';

// Bottom bar with live item count and total price; hidden for an empty cart.
class CartBar extends StatelessWidget {
  const CartBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<ShopProvider, ({int items, double total})>(
      selector: (_, provider) =>
          (items: provider.totalItems, total: provider.totalPrice),
      builder: (context, data, _) {
        if (data.items == 0) return const SizedBox.shrink();
        return Material(
          elevation: 8,
          color: Theme.of(context).colorScheme.surface,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${data.items} item${data.items == 1 ? '' : 's'} in cart',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          '\$${data.total.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CartScreen()),
                    ),
                    icon: const Icon(Icons.shopping_cart_checkout),
                    label: const Text('View Cart'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
