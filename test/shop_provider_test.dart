import 'package:flutter_test/flutter_test.dart';
import 'package:provider_shop/providers/shop_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<ShopProvider> createProvider() async {
    final provider = ShopProvider();
    await provider.load();
    return provider;
  }

  group('ShopProvider cart', () {
    test('adding items updates item count and total price', () async {
      final shop = await createProvider();
      shop.addToCart(1);
      shop.addToCart(1);
      shop.addToCart(2);

      expect(shop.totalItems, 3);
      expect(
        shop.totalPrice,
        closeTo(
          shop.productById(1).price * 2 + shop.productById(2).price,
          0.001,
        ),
      );
      expect(shop.cartItems.map((p) => p.id), [1, 2]);
    });

    test('updateQuantity sets, clamps and removes', () async {
      final shop = await createProvider();
      shop.updateQuantity(3, 5);
      expect(shop.quantityOf(3), 5);

      shop.updateQuantity(3, 500);
      expect(shop.quantityOf(3), ShopProvider.maxQuantity);

      shop.updateQuantity(3, -4);
      expect(shop.quantityOf(3), 0);
      expect(shop.cartItems, isEmpty);
    });

    test('decrement and removeFromCart', () async {
      final shop = await createProvider();
      shop.updateQuantity(4, 2);
      shop.decrementQuantity(4);
      expect(shop.quantityOf(4), 1);

      shop.removeFromCart(4);
      expect(shop.quantityOf(4), 0);
    });

    test('clearCart empties everything', () async {
      final shop = await createProvider();
      shop.addToCart(1);
      shop.addToCart(5);
      shop.clearCart();
      expect(shop.totalItems, 0);
      expect(shop.totalPrice, 0);
    });

    test('notifies listeners on every change', () async {
      final shop = await createProvider();
      var notifications = 0;
      shop.addListener(() => notifications++);

      shop.addToCart(1); // 1
      shop.toggleFavorite(1); // 2
      shop.setSearchQuery('audio'); // 3
      shop.removeFromCart(1); // 4

      expect(notifications, 4);
    });
  });

  group('ShopProvider favorites and search', () {
    test('toggleFavorite adds and removes', () async {
      final shop = await createProvider();
      shop.toggleFavorite(2);
      expect(shop.isFavorite(2), isTrue);
      expect(shop.favoriteProductIds, [2]);

      shop.toggleFavorite(2);
      expect(shop.isFavorite(2), isFalse);
      expect(shop.favoriteProductIds, isEmpty);
    });

    test('search filters by name and category, case-insensitively', () async {
      final shop = await createProvider();

      shop.setSearchQuery('HEADPHONES');
      expect(shop.filteredProducts.map((p) => p.name), ['Wireless Headphones']);

      shop.setSearchQuery('audio');
      expect(shop.filteredProducts.every((p) => p.category == 'Audio'), isTrue);
      expect(shop.filteredProducts.length, greaterThan(1));

      shop.setSearchQuery('zzz');
      expect(shop.filteredProducts, isEmpty);

      shop.setSearchQuery('');
      expect(shop.filteredProducts.length, shop.products.length);
    });
  });

  group('ShopProvider persistence', () {
    test('cart and favorites survive a restart', () async {
      final first = await createProvider();
      first.updateQuantity(1, 3);
      first.addToCart(6);
      first.toggleFavorite(9);
      await first.pendingSave;

      final second = await createProvider(); // simulates relaunching the app
      expect(second.quantityOf(1), 3);
      expect(second.quantityOf(6), 1);
      expect(second.isFavorite(9), isTrue);
      expect(second.totalItems, 4);
    });

    test('removed items stay removed after a restart', () async {
      final first = await createProvider();
      first.addToCart(2);
      first.removeFromCart(2);
      await first.pendingSave;

      final second = await createProvider();
      expect(second.cartItems, isEmpty);
    });
  });
}
