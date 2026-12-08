# Provider Shop

A Flutter shopping app that demonstrates state management with the [`provider`](https://pub.dev/packages/provider) package. A single `ChangeNotifier` holds the product list, the cart, the favorites and the search text, and every screen reads from it. No data is passed through widget constructors.

## Features

- **Product list** with live search by name or category
- **Cart** with add, remove, quantity update (+ / -), clear cart and an UNDO snackbar after removing an item
- **Totals** for the number of items and the total price, always up to date
- **Favorites** with a heart toggle on every product and a dedicated favorites screen
- **Local persistence** of the cart and favorites with `shared_preferences`, so they survive an app restart
- **Optimized rebuilds** using `Selector`, so widgets redraw only when the data they show changes
- **Responsive layout** with content centered and width-limited on large screens
- **Unit and widget tests** for the provider and for cross-screen updates

## Tech stack

| Technology | Purpose |
|---|---|
| Flutter / Dart | UI framework and language |
| `provider` | State management (`ChangeNotifier`, `ChangeNotifierProvider`, `Selector`) |
| `shared_preferences` | Local storage for the cart and favorites |
| Material 3 | Design system |

## Project structure

```
lib/
├── main.dart                     # App entry point, registers the provider
├── models/
│   └── product.dart              # Product data model (id, name, price, quantity, ...)
├── providers/
│   └── shop_provider.dart        # ShopProvider (ChangeNotifier): all app state and logic
├── screens/
│   ├── home_screen.dart          # Product list + search + cart summary bar
│   ├── cart_screen.dart          # Cart details, quantities, totals
│   └── favorites_screen.dart     # Favorite products
└── widgets/
    ├── app_bar_buttons.dart      # Cart and favorites icons with badges
    ├── cart_bar.dart      
    ├── cart_item_card.dart      # Cart and favorites icons with badges
    ├── empty_state.dart      # Cart and favorites icons with badges 
    ├── product_list.dart      # Cart and favorites icons with badges
    ├── product_tile.dart         # Product row (add, stepper, favorite)
    ├── quantity_stepper.dart     # [-] 2 [+] control
    └── summary_panel.dart          # Reusable "nothing here" message
test/
├── shop_provider_test.dart       # Unit tests for ShopProvider
└── app_flow_test.dart            # Widget tests across screens
```

## How Provider and ChangeNotifier work in this app

### The idea

Without a state management solution, data that several screens need (like the cart) has to be passed down through constructors, or lifted up and passed back with callbacks. Provider avoids this. The app keeps its shared state in **one object**, places that object **high in the widget tree**, and lets any widget below it **read the state and react to changes**.

There are three pieces.

### 1. `ChangeNotifier`: the state holder

`ShopProvider` (`lib/providers/shop_provider.dart`) extends `ChangeNotifier`. It owns:

- the list of products (with each product's cart `quantity`)
- the set of favorite product IDs
- the current search text

It exposes read-only getters such as `cartItems`, `totalItems`, `totalPrice`, `filteredProducts` and `isFavorite(id)`, and methods that change the state: `addToCart`, `decrementQuantity`, `removeFromCart`, `updateQuantity`, `clearCart`, `toggleFavorite` and `setSearchQuery`.

Every method that changes state follows the same pattern:

```dart
void updateQuantity(int id, int quantity) {
  // 1. change the data
  _products[index] = _products[index].copyWith(quantity: clamped);
  // 2. tell every listener that something changed
  notifyListeners();
  // 3. save to SharedPreferences
  _persist();
}
```

`notifyListeners()` is what makes the UI update. It tells every widget that is listening to this object that the data changed and that they should rebuild if they care.

### 2. `ChangeNotifierProvider`: making the state available

In `lib/main.dart` the provider is created once and placed **above** `MaterialApp`:

```dart
ChangeNotifierProvider(
  create: (_) => ShopProvider()..load(),   // load() restores saved data
  child: MaterialApp(home: const HomeScreen(), ...),
)
```

Because it sits above `MaterialApp`, every screen pushed with `Navigator` (cart, favorites) can reach the same `ShopProvider` instance. `ChangeNotifierProvider` also disposes the object when the app closes.

### 3. Reading and updating state from widgets

Widgets reach the provider through `BuildContext`. The app uses three ways, each for a different job:

| Tool | Listens to changes? | Used for |
|---|---|---|
| `context.watch<ShopProvider>()` | Yes, rebuilds the whole widget | `CartScreen`, which shows the full cart |
| `context.read<ShopProvider>()` | No | Calling methods from buttons: `shop.addToCart(id)` |
| `Selector<ShopProvider, T>` | Yes, but only when the selected value changes | Badges, product list, product tiles, bottom cart bar |

**`Selector` in practice.** A `Selector` picks a small piece of the state and rebuilds only when that piece changes. For example, the cart badge in the app bar only cares about the total item count:

```dart
Selector<ShopProvider, int>(
  selector: (_, shop) => shop.totalItems,
  builder: (context, count, _) => Badge(label: Text('$count'), ...),
)
```

Changing a product's quantity from 1 to 2 changes `totalItems`, so the badge rebuilds. Toggling a favorite does not change it, so the badge is left alone.

Each `ProductTile` receives only a product ID and selects its own product and favorite flag. `Product` implements `==`, so Selector can tell when that specific product really changed. Adding one product to the cart redraws that one tile, not the whole list.

### Data flow

```
User taps "Add"
      │
      ▼
context.read<ShopProvider>().addToCart(id)
      │
      ▼
ShopProvider updates its data ──► notifyListeners() ──► _persist() (SharedPreferences)
      │
      ▼
Every watching widget checks whether its selected value changed
      │
      ▼
Only the affected widgets rebuild
(product tile, cart badge, bottom bar, cart screen if open)
```

This is why a change on the home screen shows up on the cart screen with no manual wiring: both read from the same `ShopProvider`.

### Persistence

On startup `ShopProvider.load()` reads the saved cart quantities and favorite IDs from `shared_preferences`. After every change `_persist()` writes them back. Writes are queued so they always finish in the order they were requested.

## Getting started

### Prerequisites

- Flutter SDK (Dart 3 or later; the code uses records and Material 3's `Badge`)
- An Android emulator, iOS simulator, or a physical device

### Run the app

```bash
git clone <your-repo-url>
cd provider_shop
flutter pub get
flutter run
```

### Run the tests

```bash
flutter test
```

The tests cover adding, updating, removing and clearing cart items, favorites, search filtering, listener notifications, persistence across a simulated restart, and state sharing between the home, cart and favorites screens.

## Troubleshooting

**Windows: `Could not close incremental caches ... this and base files have different roots`**
This happens when the project and the Flutter pub cache are on different drives (for example the project on `F:\` and the cache on `C:\`). Either keep the project on the same drive as the pub cache, or add this line to `android/gradle.properties`:

```properties
kotlin.incremental=false
```

Then run `flutter clean` and `flutter run` again.

## License

Add your license here (for example MIT).
