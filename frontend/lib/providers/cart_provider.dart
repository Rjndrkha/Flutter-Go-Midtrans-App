import 'package:flutter/material.dart';
import '../models/product_model.dart';

class CartItem {
  final Product product;
  int quantity;
  bool isSelected;

  CartItem({required this.product, this.quantity = 1, this.isSelected = true});
}

class CartProvider with ChangeNotifier {
  Map<int, CartItem> _items = {};
  Map<int, CartItem> get items => _items;

  double get totalAmount {
    double total = 0.0;
    _items.forEach((key, item) {
      if (item.isSelected) {
        total += item.product.price * item.quantity;
      }
    });
    return total;
  }

  int get itemCount => _items.length;

  void toggleSelection(int productId) {
    if (_items.containsKey(productId)) {
      _items[productId]!.isSelected = !_items[productId]!.isSelected;
      notifyListeners();
    }
  }

  void addQuantity(int productId) {
    if (_items.containsKey(productId)) {
      _items[productId]!.quantity++;
      notifyListeners();
    }
  }

  void reduceQuantity(int productId) {
    if (_items.containsKey(productId)) {
      if (_items[productId]!.quantity > 1) {
        _items[productId]!.quantity--;
      } else {
        _items.remove(productId);
      }
      notifyListeners();
    }
  }

  void addToCart(Product product) {
    if (_items.containsKey(product.id)) {
      _items.update(
        product.id,
        (existing) => CartItem(
          product: existing.product,
          quantity: existing.quantity + 1,
          isSelected: existing.isSelected,
        ),
      );
    } else {
      _items.putIfAbsent(
        product.id,
        () => CartItem(product: product, quantity: 1),
      );
    }
    notifyListeners();
  }

  void removeItem(int productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clearCart() {
    _items = {};
    notifyListeners();
  }

  void clearSelectedItems() {
    _items.removeWhere((key, item) => item.isSelected);
    notifyListeners();
  }
}
