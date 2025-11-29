import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/routes/app_routes.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/image_path.dart';
import 'package:hamdann71/feature/common/onboarding/controller/onboard_controller.dart';
import 'package:hamdann71/feature/common/onboarding/view/widgets/rotating_widgets.dart';

class OnboardingScreen extends StatelessWidget {
  OnboardingScreen({super.key});

  final OnboardController controller = Get.put(OnboardController());
  final PageController pageController = PageController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(
          left: 20,
          right: 20,
          top: 50,
          bottom: 20,
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              /// Rotating Circle (same for all pages)
              RotatingCircle(
                radius: 120,
                items: [
                  _buildImage(ImagePath.onBoading9, 60),
                  _buildImage(ImagePath.onBoading8, 45),
                  _buildImage(ImagePath.onBoading6, 48),
                  _buildImage(ImagePath.onBoading1, 60),
                  _buildImage(ImagePath.onBoading7, 45),
                  _buildImage(ImagePath.onBoading2, 60),
                  _buildImage(ImagePath.onBoading3, 48),
                  _buildImage(ImagePath.onBoading4, 38),
                  _buildImage(ImagePath.onBoading5, 38),
                ],
                center: _buildImage(ImagePath.logo, 60),
              ),

              const SizedBox(height: 30),

              /// PageView only for text
              SizedBox(
                height: 170.h,
                child: PageView.builder(
                  controller: pageController,
                  onPageChanged: controller.updatePage,
                  itemCount: controller.titles.length,
                  itemBuilder: (_, index) {
                    return _buildTextPage(
                      controller.titles[index],
                      controller.subtitles[index],
                    );
                  },
                ),
              ),

              const SizedBox(height: 30),

              /// Button
              Obx(() {
                final isLast =
                    controller.currentPage.value ==
                    controller.titles.length - 1;

                return CommonButton(
                  text: isLast ? 'Get Started' : 'Next',
                  onTap: () {
                    if (isLast) {
                      StorageService.completeOnboarding();
                      Get.offAllNamed(AppRoute.role); //go to role screen
                    } else {
                      pageController.nextPage(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  /// Helper to build rotating images
  Widget _buildImage(String path, double size) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(
        path,
        fit: BoxFit.cover,
        width: size.w,
        height: size.w,
      ),
    );
  }

  /// Helper to build text page
  Widget _buildTextPage(String title, String subtitle) {
    return Column(
      children: [
        Text(
          title,
          style: getTextStyle(fontSize: 24, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Text(
          subtitle,
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.subtitle89,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
