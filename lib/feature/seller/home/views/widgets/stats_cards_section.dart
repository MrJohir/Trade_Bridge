import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/order/order_home/controller/order_home_controller.dart';

class StatsCardsSection extends StatelessWidget {
  const StatsCardsSection({super.key});

  @override
  Widget build(BuildContext context) {
    // Get your order controller
    final OrderHomeController orderController = Get.find<OrderHomeController>();

    return Row(
      children: [
        Expanded(
          child: Obx(() {
            // For total sales
            final totalSales = orderController.totalSales.value;
            return _buildStatsCard(
              icon: Icons.account_balance_wallet_outlined,
              iconColor: const Color(0xFFFFA600),
              iconBgColor: const Color(0x1AFFA600),
              label: 'Total Sales',
              value: totalSales,
              currency: 'AED',
              valueColor: const Color(0xFFFFA600),
            );
          }),
        ),
        5.horizontalSpace,

        /// total orders card
        Expanded(
          child: Obx(
            () => _buildStatsCard(
              icon: Icons.inventory_2_outlined,
              iconColor: const Color(0xFF8A38F5),
              iconBgColor: const Color(0x1A8A38F5),
              label: 'Total Orders',
              value: orderController.totalOrders.value.toDouble(),
              valueColor: const Color(0xFF8A38F5),
            ),
          ),
        ),
      ],
    );
  }

  /// helper method to build stats card
  Widget _buildStatsCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String label,
    required double value, // <- pass as double
    String? currency,
    required Color valueColor,
  }) {
    return Container(
      height: AppSizes.szH120,
      padding: EdgeInsets.all(AppSizes.szW12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
        border: Border.all(color: const Color(0xFFE5E5E5), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// icon and label
          Row(
            children: [
              Container(
                width: AppSizes.szW32,
                height: AppSizes.szH32,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(AppSizes.szR8),
                ),
                child: Icon(icon, color: iconColor, size: AppSizes.szH16),
              ),
              SizedBox(width: AppSizes.szW8),
              Expanded(
                child: Text(
                  label,
                  style: getTextStyle(
                    fontSize: AppSizes.font14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.gray,
                    letterSpacing: -0.28,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),

          const Spacer(),

          /// Animated value with auto-size
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: value),
            duration: const Duration(seconds: 1),
            builder: (context, val, _) {
              return FittedBox(
                fit: BoxFit.scaleDown, // Auto-reduce font if too big
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: val.toStringAsFixed(0), // count animation
                        style: getTextStyle(
                          fontSize: AppSizes.font24,
                          fontWeight: FontWeight.w600,
                          color: valueColor,
                          height: 1.2,
                        ),
                      ),
                      if (currency != null) ...[
                        TextSpan(
                          text: ' $currency',
                          style: getTextStyle(
                            fontSize: AppSizes.font24,
                            fontWeight: FontWeight.w600,
                            color: valueColor,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
