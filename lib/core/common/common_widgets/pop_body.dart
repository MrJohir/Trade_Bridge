import 'package:flutter/material.dart';
import 'package:hamdann71/feature/buyer/bottom_nav_bar/controllers/bottom_nav_bar_controller.dart';

class PopBody extends StatelessWidget {
  const PopBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, _) {
        BottomNavbarController.instance.backToHome();
      },
      child: child,
    );
  }
}
