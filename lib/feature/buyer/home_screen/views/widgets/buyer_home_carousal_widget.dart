import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:hamdann71/core/utils/image_path.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/buyer/home_screen/controllers/buyer_home_screen_controller.dart';
import 'package:hamdann71/feature/buyer/home_screen/models/buyer_home_carousel_model.dart';
import 'package:hamdann71/feature/buyer/home_screen/views/screens/promotion_products_screen.dart';

class HomeCarouselWidget extends StatelessWidget {
  HomeCarouselWidget({super.key});
  final controller = BuyerHomeScreenController.instance;
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Show loading state
      if (controller.isLoadingRx.value &&
          controller.buyerHomeCarouselModelListRx.isEmpty) {
        return _buildLoadingCarousel();
      }

      // Show placeholder if no promotional banners
      if (controller.buyerHomeCarouselModelListRx.isEmpty) {
        return _buildPlaceholderCarousel();
      }

      // Show actual carousel with promotional images
      return _buildCarouselSlider(controller.buyerHomeCarouselModelListRx);
    });
  }

  Widget _buildLoadingCarousel() {
    return Container(
      height: AppSizes.szH200,
      margin: EdgeInsets.symmetric(horizontal: AppSizes.szW16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.szR16),
        color: Colors.grey[300],
      ),
    );
  }

  Widget _buildPlaceholderCarousel() {
    return Container(
      height: AppSizes.szH200,
      margin: EdgeInsets.symmetric(horizontal: AppSizes.szW16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.szR16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.szR16),
        child: Image.asset(
          ImagePath.homeCarouselPng,
          fit: BoxFit.cover,
          width: double.infinity,
        ),
      ),
    );
  }

  Widget _buildCarouselSlider(List<BuyerHomeCarouselModel> carouselItems) {
    return CarouselSlider.builder(
      itemCount: carouselItems.length,
      itemBuilder: (context, index, realIndex) {
        final carouselItem = carouselItems[index];
        return _buildCarouselItem(carouselItem);
      },
      options: CarouselOptions(
        autoPlay: true,
        viewportFraction: 0.9,
        aspectRatio: 2.06 / 1,
        height: AppSizes.szH200,
        enableInfiniteScroll: carouselItems.length > 1,
        // autoPlay: carouselItems.length > 1,
        autoPlayInterval: const Duration(seconds: 4),
        autoPlayAnimationDuration: const Duration(milliseconds: 800),
        autoPlayCurve: Curves.fastOutSlowIn,
        enlargeCenterPage: true,
        scrollDirection: Axis.horizontal,
      ),
    );
  }

  Widget _buildCarouselItem(BuyerHomeCarouselModel carouselItem) {
    return GestureDetector(
      onTap: () {
        // Navigate to promotion products screen
        Get.to(
          () => PromotionProductsScreen(
            promotionId: carouselItem.id,
            promotionName: carouselItem.promotionName,
          ),
        );
        controller.addViews(carouselItem.id);
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.szR16),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.szR16),
          child: CachedNetworkImage(
            imageUrl: carouselItem.promotionImage,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.grey[300],
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey[300],
              child: Image.asset(ImagePath.homeCarouselPng, fit: BoxFit.cover),
            ),
          ),
        ),
      ),
    );
  }
}
