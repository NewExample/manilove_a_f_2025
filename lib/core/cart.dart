// lib/core/cart.dart
import 'package:flutter/foundation.dart';
import '../features/home/home_repository.dart';

class CartItem {
  final Product product;
  int qty;
  CartItem({required this.product, this.qty = 1});
}

class Cart extends ChangeNotifier {
  Cart._();
  static final Cart instance = Cart._();

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  void add(Product p, {int qty = 1}) {
    final i = _items.indexWhere((e) => e.product.id == p.id);
    if (i >= 0) {
      _items[i].qty += qty;
    } else {
      _items.add(CartItem(product: p, qty: qty));
    }
    notifyListeners();
  }

  void increment(Product p) {
    final i = _items.indexWhere((e) => e.product.id == p.id);
    if (i >= 0) {
      _items[i].qty++;
      notifyListeners();
    }
  }

  void decrement(Product p) {
    final i = _items.indexWhere((e) => e.product.id == p.id);
    if (i >= 0) {
      if (_items[i].qty > 1) {
        _items[i].qty--;
      } else {
        _items.removeAt(i);
      }
      notifyListeners();
    }
  }

  void remove(Product p) {
    _items.removeWhere((e) => e.product.id == p.id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  int get totalCount => _items.fold(0, (s, e) => s + e.qty);
  double get subtotal =>
      _items.fold(0, (s, e) => s + e.product.price * e.qty);
}