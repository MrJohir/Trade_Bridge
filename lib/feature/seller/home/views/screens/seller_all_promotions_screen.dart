import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/home/controllers/seller_home_controller.dart';
import 'package:hamdann71/feature/seller/home/models/marketing_promotion_model.dart';
import 'package:shimmer/shimmer.dart';

class SellerAllPromotionsScreen extends StatelessWidget {
  const SellerAllPromotionsScreen({super.key});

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
                title: 'Marketing & Promotions',
                showBackButton: true,
              ),
              SizedBox(height: AppSizes.szH16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.fetchMarketingPromotions,
                  child: Obx(() {
                    if (controller.isPromotionsLoading.value &&
                        controller.marketingPromotions.isEmpty) {
                      return const _PromotionSkeletonList();
                    }

                    if (controller.promotionsError.isNotEmpty) {
                      return _ErrorView(
                        message: controller.promotionsError.value,
                        onRetry: controller.fetchMarketingPromotions,
                      );
                    }

                    if (controller.marketingPromotions.isEmpty) {
                      return const _EmptyView();
                    }

                    return ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: controller.marketingPromotions.length,
                      separatorBuilder: (_, __) =>
                          SizedBox(height: AppSizes.szH12),
                      itemBuilder: (context, index) {
                        final promotion = controller.marketingPromotions[index];
                        return _PromotionTile(promotion: promotion);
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

class _PromotionTile extends StatelessWidget {
  const _PromotionTile({required this.promotion});

  final MarketingPromotionModel promotion;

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
          /// promotion icon
          Container(
            width: AppSizes.szW48,
            height: AppSizes.szH48,
            decoration: BoxDecoration(
              color: const Color(0x1A1565D8), // blue with opacity
              borderRadius: BorderRadius.circular(AppSizes.szR8),
            ),
            child: Icon(
              Icons.local_offer_outlined,
              color: const Color(0xFF1565D8),
              size: AppSizes.szH24,
            ),
          ),

          SizedBox(width: AppSizes.szW12),

          /// promotion info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// promotion name
                Text(
                  promotion.promotionName,
                  style: getTextStyle(
                    fontSize: AppSizes.font16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.black56,
                    letterSpacing: -0.32,
                    height: 1.3,
                  ),
                ),
                SizedBox(height: AppSizes.szH4),

                /// discount description
                Text(
                  promotion.discountText,
                  style: getTextStyle(
                    fontSize: AppSizes.font12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.subtitle89,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: AppSizes.szH8),

                /// promotion details (end date)
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: AppSizes.szH12,
                      color: AppColors.gray,
                    ),
                    SizedBox(width: AppSizes.szW4),
                    Text(
                      promotion.endDateText,
                      style: getTextStyle(
                        fontSize: AppSizes.font12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.gray,
                        height: 1.5,
                      ),
                    ),
                    SizedBox(width: AppSizes.szW12),
                    Icon(
                      Icons.trending_up,
                      size: AppSizes.szH12,
                      color: AppColors.gray,
                    ),
                    SizedBox(width: AppSizes.szW4),
                    Text(
                      '123 Uses', 
                      style: getTextStyle(
                        fontSize: AppSizes.font12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.gray,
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
              color: promotion.isActive
                  ? const Color(0x1A6B8E23) // green with opacity
                  : const Color(0x1A9E9E9E), // gray with opacity
              borderRadius: BorderRadius.circular(AppSizes.szR8),
            ),
            child: Text(
              promotion.statusText,
              style: getTextStyle(
                fontSize: AppSizes.font12,
                fontWeight: FontWeight.w500,
                color: promotion.isActive
                    ? const Color(0xFF6B8E23) // olivedrab
                    : const Color(0xFF9E9E9E), // gray
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PromotionSkeletonList extends StatelessWidget {
  const _PromotionSkeletonList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: 6,
      separatorBuilder: (_, __) => SizedBox(height: AppSizes.szH12),
      itemBuilder: (_, __) => const _PromotionSkeleton(),
    );
  }
}

class _PromotionSkeleton extends StatelessWidget {
  const _PromotionSkeleton();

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
                    height: AppSizes.szH12,
                    width: AppSizes.szW120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSizes.szR4),
                    ),
                  ),
                  SizedBox(height: AppSizes.szH8),
                  Container(
                    height: AppSizes.szH12,
                    width: AppSizes.szW100,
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
              width: AppSizes.szW50,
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
            Icons.local_offer_outlined,
            size: AppSizes.szH50,
            color: AppColors.gray8E,
          ),
          SizedBox(height: AppSizes.szH16),
          Text(
            'No promotions available',
            style: getTextStyle(
              fontSize: AppSizes.font16,
              fontWeight: FontWeight.w500,
              color: AppColors.black56,
            ),
          ),
          SizedBox(height: AppSizes.szH8),
          Text(
            'Create promotions to boost your sales',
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
