import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/cart.dart';

class CartBadge extends StatelessWidget {
  const CartBadge({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('badge build');

    // Level 3 version (rebuilds on EVERY notifyListeners):
    // final n = context.watch<Cart>().count;
    //
    // Level 4 version: rebuilds only when `count` itself changes.
    final n = context.select<Cart, int>((c) => c.count);

    return IconButton(
      icon: Badge(label: Text('$n'), child: const Icon(Icons.shopping_cart)),
      onPressed: () => Navigator.of(context).pushNamed('/cart'),
    );
  }
}
