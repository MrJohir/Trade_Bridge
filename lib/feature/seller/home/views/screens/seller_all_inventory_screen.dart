import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/home/controllers/seller_home_controller.dart';
import 'package:hamdann71/feature/seller/home/models/inventory_status_model.dart';
import 'package:shimmer/shimmer.dart';

class SellerAllInventoryScreen extends StatelessWidget {
  const SellerAllInventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SellerHomeController controller = Get.find<SellerHomeController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.szW16,
            vertical: AppSizes.szH16,
          ),
          child: Column(
            children: [
              const CommonAppbar(
                title: 'Inventory Status',
                showBackButton: true,
              ),
              SizedBox(height: AppSizes.szH16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.fetchInventoryStatus,
                  child: Obx(() {
                    if (controller.isInventoryLoading.value &&
                        controller.inventoryStatusList.isEmpty) {
                      return const _InventorySkeletonList();
                    }

                    if (controller.inventoryError.isNotEmpty) {
                      return _ErrorView(
                        message: controller.inventoryError.value,
                        onRetry: controller.fetchInventoryStatus,
                      );
                    }

                    if (controller.inventoryStatusList.isEmpty) {
                      return const _EmptyView();
                    }

                    return ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: controller.inventoryStatusList.length,
                      separatorBuilder: (_, __) =>
                          SizedBox(height: AppSizes.szH12),
                      itemBuilder: (context, index) {
                        final item = controller.inventoryStatusList[index];
                        return _InventoryTile(item: item);
                      },
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InventoryTile extends StatelessWidget {
  const _InventoryTile({required this.item});

  final InventoryStatusModel item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSizes.szW12),
      decoration: BoxDecoration(
        color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
        border: Border.all(color: const Color(0xFFE5E5E5), width: 1),
      ),
      child: Row(
        children: [
          /// product icon
          Container(
            width: AppSizes.szW48,
            height: AppSizes.szH48,
            decoration: BoxDecoration(
              color: const Color(0xFFE7EDEE),
              borderRadius: BorderRadius.circular(AppSizes.szR8),
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              color: AppColors.darkTeal,
              size: AppSizes.szH24,
            ),
          ),

          SizedBox(width: AppSizes.szW12),

          /// product info with progress bar
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// product name
                Text(
                  item.name,
                  style: getTextStyle(
                    fontSize: AppSizes.font16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.black56,
                    letterSpacing: -0.32,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: AppSizes.szH8),

                /// progress bar
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: AppSizes.szH8,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E5E5),
                          borderRadius: BorderRadius.circular(AppSizes.szR4),
                        ),
                        child: Stack(
                          children: [
                            /// background bar
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5E5E5),
                                borderRadius: BorderRadius.circular(
                                  AppSizes.szR4,
                                ),
                              ),
                            ),

                            /// progress bar
                            FractionallySizedBox(
                              widthFactor: item.progress,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Color(item.statusColor),
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.szR4,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: AppSizes.szW12),

                    /// quantity text
                    Text(
                      '${item.quantity} left',
                      style: getTextStyle(
                        fontSize: AppSizes.font14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.gray,
                        letterSpacing: -0.28,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(width: AppSizes.szW12),

          /// status badge
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSizes.szW10,
              vertical: AppSizes.szH6,
            ),
            decoration: BoxDecoration(
              color: Color(item.statusColor).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSizes.szR8),
            ),
            child: Text(
              item.statusText,
              style: getTextStyle(
                fontSize: AppSizes.font12,
                fontWeight: FontWeight.w500,
                color: Color(item.statusColor),
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InventorySkeletonList extends StatelessWidget {
  const _InventorySkeletonList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: 8,
      separatorBuilder: (_, __) => SizedBox(height: AppSizes.szH12),
      itemBuilder: (_, __) => const _InventorySkeleton(),
    );
  }
}

class _InventorySkeleton extends StatelessWidget {
  const _InventorySkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        padding: EdgeInsets.all(AppSizes.szW12),
        decoration: BoxDecoration(
          color: AppColors.offWhite,
          borderRadius: BorderRadius.circular(AppSizes.szR12),
          border: Border.all(color: const Color(0xFFE5E5E5), width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: AppSizes.szW48,
              height: AppSizes.szH48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSizes.szR8),
              ),
            ),
            SizedBox(width: AppSizes.szW12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: AppSizes.szH14,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSizes.szR4),
                    ),
                  ),
                  SizedBox(height: AppSizes.szH8),
                  Container(
                    height: AppSizes.szH8,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSizes.szR4),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: AppSizes.szW12),
            Container(
              height: AppSizes.szH24,
              width: AppSizes.szW4,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSizes.szR8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: AppSizes.szH50,
            color: AppColors.gray8E,
          ),
          SizedBox(height: AppSizes.szH16),
          Text(
            'No inventory items found',
            style: getTextStyle(
              fontSize: AppSizes.font16,
              fontWeight: FontWeight.w500,
              color: AppColors.black56,
            ),
          ),
          SizedBox(height: AppSizes.szH8),
          Text(
            'Add products to track your inventory',
            style: getTextStyle(
              fontSize: AppSizes.font14,
              fontWeight: FontWeight.w400,
              color: AppColors.gray8E,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            size: AppSizes.szH50,
            color: AppColors.redError,
          ),
          SizedBox(height: AppSizes.szH16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: getTextStyle(
              fontSize: AppSizes.font14,
              fontWeight: FontWeight.w400,
              color: AppColors.redError,
            ),
          ),
          SizedBox(height: AppSizes.szH16),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.darkTeal,
              padding: EdgeInsets.symmetric(
                horizontal: AppSizes.szW24,
                vertical: AppSizes.szH12,
              ),
            ),
            child: Text(
              'Try Again',
              style: getTextStyle(
                fontSize: AppSizes.font14,
                fontWeight: FontWeight.w500,
                color: AppColors.offWhite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
