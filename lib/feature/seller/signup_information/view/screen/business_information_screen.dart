import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/core/utils/image_path.dart';
import 'package:hamdann71/core/utils/svg-icon_helper.dart';
import 'package:hamdann71/feature/common/auth/view/screen/login_screen.dart';
import 'package:hamdann71/feature/seller/signup_information/controller/business_information_controller.dart';
import 'package:hamdann71/feature/seller/signup_information/controller/seller_sign_api_controller.dart';

class BusinessInformationScreen extends StatelessWidget {
  BusinessInformationScreen({super.key});
  final controller = Get.put(BusinessInformationController());
  final SellerSignupController sellerSignupController = Get.put(
    SellerSignupController(),
  );

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BusinessInformationController>(
      init: BusinessInformationController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F7F2), // Off white background
          body: SafeArea(
            child: Column(
              children: [
                /// Custom App Bar
                _buildAppBar(),

                /// Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 40.h),

                          /// Business Information Form
                          _buildBusinessForm(controller),

                          SizedBox(height: 40.h),

                          /// Action Buttons
                          _buildActionButtons(controller),

                          SizedBox(height: 24.h),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Custom App Bar
  Widget _buildAppBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        children: [
          /// Back Button
          InkWell(
            onTap: () => Get.back(),
            child: Container(
              height: 48.h,
              width: 48.w,
              decoration: BoxDecoration(
                color: const Color(
                  0xFFFEFEFE,
                ), // Foundation/OFF White/off white-50
                borderRadius: BorderRadius.circular(46.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 19.4,
                    offset: const Offset(5, 4),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.arrow_back_ios_new,
                  size: 20.sp,
                  color: const Color(0xFF242424), // Foundation/Grey/G400
                ),
              ),
            ),
          ),

          SizedBox(width: 20.w),

          /// Title
          Expanded(
            child: Text(
              'Business Information',
              textAlign: TextAlign.center,
              style: getTextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF242424), // Foundation/Grey/G400
                letterSpacing: -0.28,
              ),
            ),
          ),

          SizedBox(width: 68.w), // Balance the back button
        ],
      ),
    );
  }

  /// Business Information Form
  Widget _buildBusinessForm(BusinessInformationController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Business Name Field
        _buildInputField(
          label: 'Business Name',
          placeholder: 'Enter your name',
          controller: controller.businessNameController,
        ),

        SizedBox(height: 20.h),

        /// Business Type Dropdown
        Obx(
          () => _buildDropdownField(
            label: 'Business Type',
            placeholder: 'Select Business Type',
            value: controller.selectedBusinessType.value.isEmpty
                ? null
                : controller.selectedBusinessType.value,
            onTap: () => controller.showBusinessTypeBottomSheet(),
          ),
        ),

        SizedBox(height: 20.h),

        /// Business Description Field
        _buildTextAreaField(
          label: 'Business Description',
          placeholder: 'Business Description',
          controller: controller.businessDescriptionController,
        ),

        SizedBox(height: 20.h),

        /// Country Dropdown
        _buildDropdownField(
          label: 'Country',
          value: controller.selectedCountry.value,
          onTap: () => controller.showCountrySelection(),
          showFlag: true,
          controller: controller,
        ),

        SizedBox(height: 20.h),

        /// Phone Number Field with Country Code
        _buildPhoneNumberField(controller),

        SizedBox(height: 20.h),

        /// Business Logo/Image Upload
        _buildImageUploadField(controller),
      ],
    );
  }

  /// Input Field Widget
  Widget _buildInputField({
    required String label,
    required String placeholder,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Label
        Text(
          label,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF565656), // Foundation/Grey/G200
            letterSpacing: -0.28,
          ),
        ),

        SizedBox(height: 8.h),

        /// Input Field
        Container(
          height: 60.h,
          decoration: BoxDecoration(
            color: const Color(
              0xFFFAFAF6,
            ), // Foundation/OFF White/off white-300
            borderRadius: BorderRadius.circular(84.r),
            border: Border.all(
              color: const Color(0xFFE2E1DC), // Border color
              width: 1,
            ),
          ),
          child: TextFormField(
            controller: controller,
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF242424),
            ),
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF898989), // Foundation/Grey/G100
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 18.h,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  /// Dropdown Field Widget
  Widget _buildDropdownField({
    required String label,
    String? placeholder,
    String? value,
    required VoidCallback onTap,
    bool showFlag = false,
    BusinessInformationController? controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Label
        Text(
          label,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF565656), // Foundation/Grey/G200
            letterSpacing: -0.28,
          ),
        ),

        SizedBox(height: 8.h),

        /// Dropdown Field
        InkWell(
          onTap: onTap,
          child: Container(
            height: 60.h,
            decoration: BoxDecoration(
              color: const Color(
                0xFFFAFAF6,
              ), // Foundation/OFF White/off white-300
              borderRadius: BorderRadius.circular(84.r),
              border: Border.all(
                color: const Color(0xFFE2E1DC), // Border color
                width: 1,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  /// Flag for Country field
                  if (showFlag && controller != null) ...[
                    Center(
                      child: Obx(
                        () => Text(
                          controller.selectedCountryFlag.value,
                          style: TextStyle(fontSize: 24.sp),
                        ),
                      ),
                    ),
                    SizedBox(width: 14.w),
                  ],

                  /// Text Content
                  Expanded(
                    child: Text(
                      value ?? placeholder ?? '',
                      style: getTextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: value != null
                            ? const Color(0xFF242424)
                            : const Color(0xFF898989), // Placeholder color
                      ),
                    ),
                  ),

                  /// Dropdown Arrow
                  SvgIconHelper.buildIcon(
                    assetPath: IconPath.bottomArrowIcon,
                    color: const Color(0xFF898989),
                    height: 24.h,
                    width: 24.w,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Text Area Field Widget
  Widget _buildTextAreaField({
    required String label,
    required String placeholder,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Label
        Text(
          label,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF565656), // Foundation/Grey/G200
            letterSpacing: -0.28,
          ),
        ),

        SizedBox(height: 8.h),

        /// Text Area Field
        Container(
          height: 130.h,
          decoration: BoxDecoration(
            color: const Color(
              0xFFFAFAF6,
            ), // Foundation/OFF White/off white-300
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(
              color: const Color(0xFFE2E1DC), // Border color
              width: 1,
            ),
          ),
          child: TextFormField(
            controller: controller,
            maxLines: null,
            expands: true,
            textAlignVertical: TextAlignVertical.top,
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF242424),
            ),
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF898989), // Foundation/Grey/G100
              ),
              contentPadding: EdgeInsets.all(16.w),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  /// Phone Number Field with Country Code
  Widget _buildPhoneNumberField(BusinessInformationController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Label
        Text(
          'Phone Number',
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF565656), // Foundation/Grey/G200
            letterSpacing: -0.28,
          ),
        ),

        SizedBox(height: 8.h),

        /// Phone Number Field
        Container(
          height: 60.h,
          decoration: BoxDecoration(
            color: const Color(
              0xFFFAFAF6,
            ), // Foundation/OFF White/off white-300
            borderRadius: BorderRadius.circular(84.r),
            border: Border.all(
              color: const Color(0xFFE2E1DC), // Border color
              width: 1,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                /// Country Flag
                Center(
                  child: Obx(
                    () => Text(
                      controller.selectedCountryFlag.value,
                      style: TextStyle(fontSize: 24.sp),
                    ),
                  ),
                ),

                SizedBox(width: 14.w),

                /// Country Code with Dropdown
                InkWell(
                  onTap: () => controller.showCountryCodeSelection(),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Obx(
                        () => Text(
                          controller.selectedCountryCode.value,
                          style: getTextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF8692A6),
                          ),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      SvgIconHelper.buildIcon(
                        assetPath: IconPath.bottomArrowIcon,
                        color: const Color(0xFF8692A6),
                        height: 20.h,
                        width: 20.w,
                      ),
                    ],
                  ),
                ),

                SizedBox(width: 12.w),

                /// Phone Number Input
                Expanded(
                  child: TextFormField(
                    controller: controller.phoneNumberController,
                    keyboardType: TextInputType.phone,
                    style: getTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF242424),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Enter phone number',
                      hintStyle: getTextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF898989),
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Image Upload Field
  Widget _buildImageUploadField(BusinessInformationController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Label
        Text(
          'Business Logo/Image',
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF565656), // Foundation/Grey/G200
            letterSpacing: -0.28,
          ),
        ),

        SizedBox(height: 8.h),

        /// Image Upload Container
        /// Image Upload Container
        InkWell(
          onTap: () => controller.pickBusinessLogo(),
          child: Obx(() {
            final imageFile = controller.selectedImageFile.value;

            return Container(
              height: 237.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAF6),
                borderRadius: BorderRadius.circular(24.r),
                border: Border.all(color: const Color(0xFFB3B3B3), width: 1),
                image: imageFile != null
                    ? DecorationImage(
                        image: FileImage(imageFile),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: imageFile == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        /// Placeholder Image
                        Container(
                          height: 100.h,
                          width: 100.w,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Image.asset(
                            ImagePath.placeholder,
                            height: 100.h,
                            width: 100.w,
                            color: Colors.grey.withValues(alpha: 0.4),
                            fit: BoxFit.cover,
                          ),
                        ),
                        SizedBox(height: 16.h),

                        /// Choose Button
                        Container(
                          width: 100.w,
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: const Color(0xFF969696),
                              width: 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'Choose',
                              style: getTextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF484848),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 16.h),

                        /// Recommended Size Text
                        Text(
                          'Recommended Size: 1024x1024px',
                          style: getTextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF696F79),
                            letterSpacing: -0.28,
                          ),
                        ),
                      ],
                    )
                  : null, // No child when image is shown — image fills container
            );
          }),
        ),
      ],
    );
  }

  /// Action Buttons
  Widget _buildActionButtons(BusinessInformationController controller) {
    return Column(
      children: [
        /// Save Information Button
        Obx(
          () => InkWell(
            onTap: () {
              sellerSignupController.submitSeller().then((value) {
                if (value) {
                  Get.offAll(
                    () => LoginScreen(),
                    transition: Transition.fadeIn,
                    duration: const Duration(seconds: 1),
                  );
                }
              });
            },
            child: Container(
              height: 48.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFE6FF2A), // Bright yellow
                borderRadius: BorderRadius.circular(30.r),
              ),
              child: Center(
                child: controller.isLoading.value
                    ? SizedBox(
                        height: 20.h,
                        width: 20.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF0C4651),
                          ),
                        ),
                      )
                    : Text(
                        'Save Information',
                        style: getTextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0C4651), // Dark teal
                        ),
                      ),
              ),
            ),
          ),
        ),

        SizedBox(height: 16.h),

        /// Skip Button
        InkWell(
          onTap: () {
            sellerSignupController.submitSeller().then((value) {
              if (value) {
                Get.offAll(
                  () => LoginScreen(),
                  transition: Transition.fadeIn,
                  duration: const Duration(seconds: 1),
                );
              }
            });
          },
          child: Container(
            height: 48.h,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30.r),
              border: Border.all(
                color: const Color(0xFF0C4651), // Dark teal
                width: 1,
              ),
            ),
            child: Center(
              child: Text(
                'Skip',
                style: getTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0C4651), // Dark teal
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
