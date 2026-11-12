import 'package:flutter/foundation.dart';

import 'book.dart';

/// The cart: a plain Dart model. No BuildContext, no SnackBar, no Navigator.
/// Every mutation ends with notifyListeners().
class Cart extends ChangeNotifier {
  final Map<Book, int> _qty = {};

  /// Read-only view: outside code cannot change the cart behind its back.
  List<Book> get items => List.unmodifiable(_qty.keys.toList());

  /// Number of distinct books.
  int get count => _qty.length;

  /// Price * quantity, summed.
  int get total =>
      _qty.entries.fold(0, (sum, e) => sum + e.key.price * e.value);

  int qtyOf(Book b) => _qty[b] ?? 0;

  /// The rule "no duplicates" lives here and nowhere else.
  /// Returns false (and does nothing) when the book is already in the cart.
  bool add(Book b) {
    if (_qty.containsKey(b)) return false;
    _qty[b] = 1;
    notifyListeners();
    return true;
  }

  void remove(Book b) {
    _qty.remove(b);
    notifyListeners();
  }

  void increment(Book b) {
    if (!_qty.containsKey(b)) return;
    _qty[b] = _qty[b]! + 1;
    notifyListeners();
  }

  void clear() {
    _qty.clear();
    notifyListeners();
  }
}
