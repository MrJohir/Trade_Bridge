import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/home/controllers/seller_home_controller.dart';
import 'package:hamdann71/feature/seller/home/views/widgets/best_selling_products_section.dart';
import 'package:hamdann71/feature/seller/home/views/widgets/inventory_status_section.dart';
import 'package:hamdann71/feature/seller/home/views/widgets/marketing_promotion_section.dart';
import 'package:hamdann71/feature/seller/home/views/widgets/order_status_section.dart';
import 'package:hamdann71/feature/seller/home/views/widgets/recent_orders_section.dart';
import 'package:hamdann71/feature/seller/home/views/widgets/stats_cards_section.dart';
import 'package:hamdann71/feature/seller/home/views/widgets/top_header_section.dart';

class SellerHomeScreen extends StatelessWidget {
  const SellerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SellerHomeController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            controller.refreshDashboard();
            controller.refreshOrderStatusCounts();
          },
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: AppSizes.szW16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: AppSizes.szH16),

                /// top header with location and notification
                const TopHeaderSection(),

                SizedBox(height: AppSizes.szH32),

                /// stats cards (total sales and orders)
                const StatsCardsSection(),

                SizedBox(height: AppSizes.szH32),

                /// order status section
                const OrderStatusSection(),

                SizedBox(height: AppSizes.szH32),

                /// best selling products
                const BestSellingProductsSection(),

                SizedBox(height: AppSizes.szH32),

                /// recent orders
                const RecentOrdersSection(),

                SizedBox(height: AppSizes.szH32),

                /// inventory status
                const InventoryStatusSection(),

                SizedBox(height: AppSizes.szH32),

                // /// financial overview
                // const FinancialOverviewSection(),

                // SizedBox(height: AppSizes.szH32),

                /// marketing & promotion
                const MarketingPromotionSection(),
                SizedBox(height: AppSizes.szH20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
