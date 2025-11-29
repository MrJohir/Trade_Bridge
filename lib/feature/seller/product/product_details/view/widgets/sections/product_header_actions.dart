import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:hamdann71/core/utils/sizer.dart';

class ProductHeaderActions extends StatelessWidget {
  const ProductHeaderActions({
    super.key,
    required this.onBackTap,
    required this.onEditTap,
  });

  final VoidCallback onBackTap;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _CircularIconButton(icon: Icons.arrow_back, onTap: onBackTap),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.szR25),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10.65, sigmaY: 10.65),
            child: Container(
              width: AppSizes.szW48,
              height: AppSizes.szH48,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.edit, color: Colors.white),
                onPressed: onEditTap,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CircularIconButton extends StatelessWidget {
  const _CircularIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 19.4,
              offset: Offset(5, 4),
            ),
          ],
        ),
        child: Icon(icon, size: AppSizes.szR24, color: const Color(0xFF0C4651)),
      ),
    );
  }
}
