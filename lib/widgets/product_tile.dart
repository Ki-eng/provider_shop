import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider_shop/models/product.dart';
import 'package:provider_shop/providers/shop_provider.dart';
import 'package:provider_shop/widgets/quantity_stepper.dart';

/// A product row. It only receives the product ID and reads everything else
/// from [ShopProvider], so no data is passed through constructors.
///
/// A [Selector] limits rebuilds: this tile redraws only when ITS product or
/// ITS favorite flag changes, not when other products change.
class ProductTile extends StatelessWidget {
  final int productId;

  const ProductTile({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    return Selector<ShopProvider, ({Product product, bool isFavorite})>(
      selector: (_, provider) => (
        product: provider.productById(productId),
        isFavorite: provider.isFavorite(productId),
      ),
      builder: (context, data, _) {
        final product = data.product;
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        // read(): call methods without subscribing to changes.
        final shop = context.read<ShopProvider>();

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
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
                            style: textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            product.category,
                            style: textTheme.bodySmall
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: data.isFavorite
                          ? 'Remove from favorites'
                          : 'Add to favorites',
                      icon: Icon(
                        data.isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: data.isFavorite ? Colors.red : Colors.grey[700],
                      ),
                      onPressed: () => shop.toggleFavorite(product.id),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: scheme.primary,
                      ),
                    ),
                    const Spacer(),
                    if (!product.isInCart)
                      FilledButton.icon(
                        onPressed: () => shop.addToCart(product.id),
                        icon: const Icon(Icons.add_shopping_cart, size: 18),
                        label: const Text('Add'),
                      )
                    else
                      QuantityStepper(
                        quantity: product.quantity,
                        // On the list, minus can go down to 0 (removes it).
                        minQuantity: 0,
                        onIncrement: () => shop.addToCart(product.id),
                        onDecrement: () => shop.decrementQuantity(product.id),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
