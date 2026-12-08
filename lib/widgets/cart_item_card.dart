import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider_shop/models/product.dart';
import 'package:provider_shop/providers/shop_provider.dart';
import 'package:provider_shop/widgets/quantity_stepper.dart';

class CartItemCard extends StatelessWidget {
  final Product product;

  const CartItemCard({super.key, required this.product});

  void _remove(BuildContext context) {
    final shop = context.read<ShopProvider>();
    final previousQuantity = product.quantity;
    shop.removeFromCart(product.id);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.name} removed from cart'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () => shop.updateQuantity(product.id, previousQuantity),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final shop = context.read<ShopProvider>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: scheme.primary.withValues(alpha: 0.1),
              child: Icon(product.icon, color: scheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '\$${product.price.toStringAsFixed(2)} each',
                    style: textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      QuantityStepper(
                        quantity: product.quantity,
                        // Min 1 here; use the delete button to remove.
                        minQuantity: 1,
                        onIncrement: () => shop.addToCart(product.id),
                        onDecrement: () => shop.decrementQuantity(product.id),
                      ),
                      Text(
                        '\$${product.totalPrice.toStringAsFixed(2)}',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Remove ${product.name}',
              icon: Icon(Icons.delete_outline, color: scheme.error),
              onPressed: () => _remove(context),
            ),
          ],
        ),
      ),
    );
  }
}
