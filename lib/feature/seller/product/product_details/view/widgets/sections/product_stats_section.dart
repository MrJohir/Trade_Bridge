import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/product/product_details/controller/product_stats_controller.dart';
import 'package:hamdann71/feature/seller/product/product_details/model/seller_product_detail_model.dart';

class ProductStatsSection extends StatelessWidget {
  const ProductStatsSection({super.key, required this.product});

  final SellerProductDetailModel product;

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProductDetailStatsController());

    // Fetch stats when widget builds
    controller.fetchStats(product.id);

    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(40.0),
            child: CircularProgressIndicator(color: AppColors.primaryColor),
          ),
        );
      }

      if (controller.error.value.isNotEmpty) {
        return Center(
          child: Padding(
            padding: EdgeInsets.all(20.r),
            child: Column(
              children: [
                Text(
                  'Failed to load statistics',
                  style: TextStyle(fontSize: 14.sp, color: Colors.red),
                ),
                SizedBox(height: 8.h),
                TextButton(
                  onPressed: () => controller.fetchStats(product.id),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        );
      }

      final stats = controller.stats.value;

      return Column(
        children: [
          // First Row - Revenue and Total Sales
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Revenue',
                  value: '${stats?.revenue.toStringAsFixed(0) ?? '0'} AED',
                  percentage: 12,
                  isPositive: true,
                  subtitle: 'from last month',
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _StatCard(
                  title: 'Total Sales',
                  value: '${stats?.totalSales ?? 0}',
                  percentage: 8,
                  isPositive: true,
                  subtitle: 'from last month',
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          // Second Row - Total Orders and Delivered Orders
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Total Orders',
                  value: '${stats?.totalOrders ?? 0}',
                  percentage: 5,
                  isPositive: true,
                  subtitle: 'from last month',
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _StatCard(
                  title: 'Delivered Orders',
                  value: '${stats?.deliveredOrders ?? 0}',
                  percentage: stats?.conversionRate.toInt() ?? 0,
                  isPositive: true,
                  subtitle: 'conversion rate',
                ),
              ),
            ],
          ),
        ],
      );
    });
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.percentage,
    required this.isPositive,
    required this.subtitle,
  });

  final String title;
  final String value;
  final int percentage;
  final bool isPositive;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 119.h,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFFCFCFC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(width: 1, color: const Color(0xFFE5E5E5)),
      ),
      child: Stack(
        children: [
          // Title
          Positioned(
            left: 12.w,
            top: 12.h,
            child: Text(
              title,
              style: getTextStyle(
                color: const Color(0xFF898A8E),
                fontSize: 12,
                fontWeight: FontWeight.w400,
                height: 1.50,
              ),
            ),
          ),

          // Value
          Positioned(
            left: 12.w,
            top: 43.h,
            child: Text(
              value,
              style: getTextStyle(
                color: const Color(0xFF333333),
                fontSize: 24,
                fontWeight: FontWeight.w500,
                height: 1.30,
              ),
            ),
          ),

          // Percentage and subtitle
          Positioned(
            left: 12.w,
            top: 88.h,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Arrow icon
                Icon(
                  isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 16.r,
                  color: isPositive ? const Color(0xFF07AD36) : Colors.red,
                ),
                SizedBox(width: 4.w),
                // Percentage and subtitle text
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$percentage% ',
                        style: getTextStyle(
                          color: isPositive
                              ? const Color(0xFF07AD36)
                              : Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          height: 1.50,
                        ),
                      ),
                      TextSpan(
                        text: subtitle,
                        style: getTextStyle(
                          color: const Color(0xFF666666),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          height: 1.50,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
