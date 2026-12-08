import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider_shop/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('changes on the home screen show up on the cart screen', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderShopApp());
    await tester.pumpAndSettle();

    // Add the first product from the home screen.
    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();

    // Open the cart: the same data is there without passing anything along.
    await tester.tap(find.byTooltip('Open cart'));
    await tester.pumpAndSettle();
    expect(find.text('Cart (1)'), findsOneWidget);
    expect(find.text('Wireless Headphones'), findsOneWidget);

    // Increase the quantity on the cart screen.
    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pumpAndSettle();
    expect(find.text('Cart (2)'), findsOneWidget);

    // Remove it: the cart shows its empty message.
    await tester.tap(find.byTooltip('Remove Wireless Headphones'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('favorites and search work across screens', (tester) async {
    await tester.pumpWidget(const ProviderShopApp());
    await tester.pumpAndSettle();

    // Favorite the first product.
    await tester.tap(find.byTooltip('Add to favorites').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Wireless Headphones'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    // Search filters the home list.
    await tester.enterText(find.byType(TextField), 'camera');
    await tester.pumpAndSettle();
    expect(find.text('Mirrorless Camera'), findsOneWidget);
    expect(find.text('Wireless Headphones'), findsNothing);
  });
}
