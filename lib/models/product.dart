import 'package:flutter/material.dart';

//A product in the shop. quantity is how many units are currently in the
// cart (0 means the product is not in the cart).
@immutable
class Product {
  final int id;
  final String name;
  final String category;
  final double price;
  final int quantity;
  final IconData icon;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.icon,
    this.quantity = 0,
  });

  /// Price of all units of this product in the cart.
  double get totalPrice => price * quantity;

  bool get isInCart => quantity > 0;

  Product copyWith({int? quantity}) {
    return Product(
      id: id,
      name: name,
      category: category,
      price: price,
      icon: icon,
      quantity: quantity ?? this.quantity,
    );
  }

  // Value equality lets Selector skip rebuilds when nothing relevant changed.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product &&
          other.id == id &&
          other.name == name &&
          other.category == category &&
          other.price == price &&
          other.quantity == quantity &&
          other.icon == icon;

  @override
  int get hashCode => Object.hash(id, name, category, price, quantity, icon);

  @override
  String toString() =>
      'Product(id: $id, name: $name, price: $price, quantity: $quantity)';
}
