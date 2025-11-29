import 'package:flutter/material.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:get/instance_manager.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

class WalletCard extends StatelessWidget {
  final double amount;
  final VoidCallback onWithdraw;

  const WalletCard({super.key, required this.amount, required this.onWithdraw});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Get.width,
      height: 102,
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: const BorderSide(width: 1, color: Color(0xFFE5E5E5)),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: Stack(
        children: [
          // Amount Text
          Positioned(
            left: 20,
            top: 32,
            child: Text(
              '\$${amount.toStringAsFixed(0)}',
              style: getTextStyle(
                color: Color(0xFF333333),
                fontSize: 32,

                fontWeight: FontWeight.w700,
                height: 1.20,
              ),
            ),
          ),
          // Withdraw Button
          Positioned(
            left: 214,
            top: 27,
            child: GestureDetector(
              onTap: onWithdraw,
              child: Container(
                width: 136,
                height: 48,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: ShapeDecoration(
                  color: AppColors.primaryColor, // Yellow color
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(35),
                  ),
                ),
                child: Center(
                  child: Text(
                    'Withdraw',
                    style: const TextStyle(
                      color: AppColors.buttontext,
                      fontSize: 18,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                      height: 1.30,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
