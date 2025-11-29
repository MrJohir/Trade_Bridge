import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:hamdann71/core/common/controller/location_controller.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/core/common/widgets/shimmer_widgets.dart';
import 'package:hamdann71/feature/buyer/home_screen/views/widgets/buyer_home_carousal_widget.dart';
import 'package:hamdann71/feature/buyer/home_screen/views/widgets/home_product_category_widget_B.dart';
import 'package:hamdann71/feature/buyer/home_screen/views/widgets/product_card.dart';
import 'package:hamdann71/feature/buyer/home_screen/controllers/buyer_home_screen_controller.dart';
import 'package:hamdann71/feature/buyer/profile_screen/controllers/buyer_profile_controller.dart';
import 'package:hamdann71/routes/app_routes.dart';

class BuyerHomeScreen extends StatelessWidget {
  const BuyerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = BuyerHomeScreenController.instance;
    final LocationController locationController = Get.put(LocationController());

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: _buildHeader(locationController),
        backgroundColor: AppColors.backgroundColor,
      ),
      body: RefreshIndicator(
        onRefresh: () => controller.refreshAllData(),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with delivery address and notification
              // SizedBox(height: AppSizes.szH20),

              // Search Bar
              // _buildSearchBar(),
              SizedBox(height: AppSizes.szH24),

              // Promotional Carousel
              HomeCarouselWidget(),

              SizedBox(height: AppSizes.szH32),

              // Categories
              const HomeProductCategoryWidget(),

              SizedBox(height: AppSizes.szH32),

              // Best Selling Section
              _buildSectionHeader('Best Selling'),

              SizedBox(height: AppSizes.szH16),

              _buildBestSellerProductList(showBestSeller: true),

              SizedBox(height: AppSizes.szH32),

              // New Arrivals Section
              _buildSectionHeader('New Arrivals'),

              SizedBox(height: AppSizes.szH16),

              _buildNewArriavalProductList(showBestSeller: false),

              SizedBox(height: AppSizes.szH32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(LocationController controller) {
    final BuyerProfileController profileController = Get.put(BuyerProfileController());
    
    return Row(
      children: [
        // Profile Avatar
        SizedBox(
          width: 40.w,
          height: 40.h,
          child: ClipOval(
            child: Obx(
              () => CachedNetworkImage(
                imageUrl: profileController.userAvatar.value,
                width: 40.w,
                height: 40.h,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: AppColors.backgroundColor,
                  child: Icon(
                    Icons.person,
                    color: AppColors.subtitle89,
                    size: 20.sp,
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: AppColors.backgroundColor,
                  child: Icon(
                    Icons.person,
                    color: AppColors.subtitle89,
                    size: 20.sp,
                  ),
                ),
              ),
            ),
          ),
        ),

        SizedBox(width: AppSizes.szW12),

        // Delivery Address
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Location',
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.subtitle89,
                ),
              ),
              Row(
                children: [
                  Obx(
                    () => Text(
                      controller.userLocation.value.isEmpty
                          ? 'Fetching location...'
                          : controller.userLocation.value,
                      style: getTextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.black2424,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.location_on,
                    color: AppColors.black2424,
                    size: 20.sp,
                  ),
                ],
              ),
            ],
          ),
        ),

        // Notification Icon
        GestureDetector(
          onTap: () {
            Get.toNamed(AppRoute.getNotificationScreen());
          },
          child: Container(
            padding: EdgeInsets.all(AppSizes.szR8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSizes.szR8),
              border: Border.all(color: const Color(0xFFE2E1DC)),
            ),
            child: Center(
              child: SvgPicture.asset(
                IconPath.notificationIcon,
                width: 20.w,
                height: 20.w,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Widget _buildSearchBar() {
  //   return Padding(
  //     padding: EdgeInsets.symmetric(horizontal: AppSizes.szW16),
  //     child: Container(
  //       // height: 48.h,
  //       decoration: BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: BorderRadius.circular(24.r),
  //         boxShadow: [
  //           BoxShadow(
  //             color: Colors.black.withValues(alpha: 0.06),
  //             blurRadius: 8,
  //             offset: const Offset(0, 2),
  //           ),
  //         ],
  //       ),
  //       child: TextField(
  //         decoration: InputDecoration(
  //           hintText: 'Search anything...',
  //           hintStyle: getTextStyle(
  //             fontSize: 14,
  //             fontWeight: FontWeight.w400,
  //             color: AppColors.subtitle89,
  //           ),
  //           prefixIcon: Icon(
  //             Icons.search,
  //             color: AppColors.subtitle89,
  //             size: 20.sp,
  //           ),
  //           border: InputBorder.none,
  //           contentPadding: EdgeInsets.symmetric(
  //             horizontal: AppSizes.szW16,
  //             vertical: AppSizes.szH12,
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSizes.szW16),
      child: Text(
        title,
        style: getTextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.black2424,
        ),
      ),
    );
  }

  Widget _buildBestSellerProductList({required bool showBestSeller}) {
    final controller = BuyerHomeScreenController.instance;

    return SizedBox(
      height: 253.h,
      child: Obx(() {
        final isLoading = controller.isLoadingRx.value;
        final list = controller.bestSellingProductsRx;

        if (isLoading && list.isEmpty) {
          return const ProductListShimmer();
        }

        if (list.isEmpty) {
          return Center(
            child: Text(
              'No products available',
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.subtitle89,
              ),
            ),
          );
        }

        return ListView.separated(
          separatorBuilder: (_, _) => SizedBox(width: AppSizes.szW16),
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.only(left: AppSizes.szW16),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final product = list[index];
            return AspectRatio(
              aspectRatio: 0.7,
              child: ProductCard(
                product: product,
                showBestSeller: showBestSeller,
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildNewArriavalProductList({required bool showBestSeller}) {
    final controller = BuyerHomeScreenController.instance;

    return SizedBox(
      height: 253.h,
      child: Obx(() {
        final isLoading = controller.isLoadingRx.value;
        final list = controller.newArrivalProductsRx;

        if (isLoading && list.isEmpty) {
          return const ProductListShimmer();
        }

        if (list.isEmpty) {
          return Center(
            child: Text(
              'No products available',
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.subtitle89,
              ),
            ),
          );
        }

        return ListView.separated(
          separatorBuilder: (_, _) => SizedBox(width: AppSizes.szW16),
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.only(left: AppSizes.szW16),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final product = list[index];
            return AspectRatio(
              aspectRatio: 0.7,
              child: ProductCard(
                product: product,
                showBestSeller: showBestSeller,
              ),
            );
          },
        );
      }),
    );
  }
}
