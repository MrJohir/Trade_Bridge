import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/feature/buyer/cart/views/screens/buyer_cart_screen.dart';

class CartScreenTest extends StatelessWidget {
  const CartScreenTest({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Cart Screen Test',
      home: const BuyerCartScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

void main() {
  runApp(const CartScreenTest());
}
