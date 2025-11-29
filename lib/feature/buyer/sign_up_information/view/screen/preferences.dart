import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/buyer/sign_up_information/controller/buyer_signup_api_controller.dart';
import 'package:hamdann71/feature/buyer/sign_up_information/controller/preference%20controller.dart';
import 'package:hamdann71/routes/app_routes.dart';

class BuyerPreferences extends StatelessWidget {
  BuyerPreferences({super.key});

  final BuyerPreferencesController controller = Get.put(
    BuyerPreferencesController(),
  );
  final BuyerSignupController buyerSignupController = Get.put(
    BuyerSignupController(),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(
          top: 60,
          left: 20,
          right: 20,
          bottom: 100,
        ),
        child: Column(
          children: [
            CommonAppbar(title: "Preferences", showBackButton: false),
            const SizedBox(height: 20),

            /// Preferences grid
            Expanded(
              child: GridView.builder(
                itemCount: controller.items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (context, index) {
                  final item = controller.items[index];
                  final title = item["title"]!;
                  final image = item["image"]!;
                  return Obx(
                    () => _buildPreferenceItem(
                      title,
                      image,
                      controller.selectedItems.contains(title),
                      () => controller.toggleSelection(title),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            /// Continue button
            Obx(
              () => CommonButton(
                text: buyerSignupController.isLoading.value
                    ? "Loading..."
                    : "Continue",
                onTap: () async {
                  debugPrint(
                    "Selected Preferences: ${controller.selectedItems}",
                  );
                  final response = await buyerSignupController.submitBuyer();

                  if (response == true) {
                    Get.offAllNamed(AppRoute.getLoginScreen());
                  }
                },
              ),
            ),
            20.verticalSpace,

            /// Continue button
            CommonButton(
              color: Colors.transparent,
              bordercolor: AppColors.buttontext,
              text: "Skip",
              onTap: () async {
                debugPrint("Selected Preferences: ${controller.selectedItems}");
                final response = await buyerSignupController.submitBuyer();

                if (response == true) {
                  Get.offAllNamed(AppRoute.getLoginScreen());
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Reusable preference item
  Widget _buildPreferenceItem(
    String title,
    String imagePath,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(15.w), // width scale for padding
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: isSelected ? AppColors.buttontext : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              imagePath,
              width: 100.w, // width scaled
              height: 100.h, // height scaled
              fit: BoxFit.contain,
            ),
            SizedBox(height: 10.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.buttontext,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
