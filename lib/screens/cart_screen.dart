import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider_shop/providers/shop_provider.dart';
import 'package:provider_shop/widgets/cart_item_card.dart';
import 'package:provider_shop/widgets/empty_state.dart';
import 'package:provider_shop/widgets/summar_panel.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch(): rebuild this screen whenever the cart changes. No data is
    // passed in through the constructor.
    final shop = context.watch<ShopProvider>();
    final items = shop.cartItems;

    return Scaffold(
      appBar: AppBar(title: Text('Cart (${shop.totalItems})')),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.remove_shopping_cart_outlined,
              title: 'Your cart is empty',
              message: 'Add products from the home screen and they will show up here.',
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: items.length,
                        itemBuilder: (context, index) => CartItemCard(
                          key: ValueKey(items[index].id),
                          product: items[index],
                        ),
                      ),
                    ),
                    SummaryPanel(
                      totalItems: shop.totalItems,
                      totalPrice: shop.totalPrice,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
