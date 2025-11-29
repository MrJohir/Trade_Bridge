import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/signup_information/controller/address_payment_controller.dart';
import 'package:hamdann71/feature/seller/signup_information/view/screen/business_information_screen.dart';

class SellerAdressAndPaymentInformmation extends StatelessWidget {
  const SellerAdressAndPaymentInformmation({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AddressPaymentController());

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            /// -- App Bar
            _buildAppBar(),

            /// -- Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 50.h),

                    /// -- Address Section
                    _buildAddressSection(controller),

                    SizedBox(height: 40.h),

                    /// -- Payment Setup Section
                    // _buildPaymentSetupSection(controller),
                    SizedBox(height: 30.h),

                    /// -- Action Buttons
                    _buildActionButtons(controller),

                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        children: [
          /// -- Back Button
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              width: 48.w,
              height: 48.h,
              decoration: BoxDecoration(
                color: AppColors.offWhite,
                borderRadius: BorderRadius.circular(46.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 19.4,
                    offset: const Offset(5, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.arrow_back,
                size: 24.sp,
                color: AppColors.textColor,
              ),
            ),
          ),

          SizedBox(width: 20.w),

          /// -- Title
          Expanded(
            child: Text(
              'Address & Payment Setup',
              style: getTextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF242424),
              ),
              textAlign: TextAlign.center,
            ),
          ),

          SizedBox(width: 68.w), // Balance for back button + spacing
        ],
      ),
    );
  }

  Widget _buildAddressSection(AddressPaymentController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// -- Address Title
        Text(
          'Address',
          style: getTextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF333333),
          ),
        ),

        SizedBox(height: 20.h),

        /// -- State Text Field
        _buildInputField(
          label: 'State',
          child: _buildTextInput(
            controller: controller.stateController,
            placeholder: 'Enter your state',
          ),
        ),

        SizedBox(height: 20.h),

        /// -- City and ZIP Row
        Row(
          children: [
            /// -- City Text Field
            Expanded(
              child: _buildInputField(
                label: 'City',
                child: _buildTextInput(
                  controller: controller.cityController,
                  placeholder: 'Enter your city',
                ),
              ),
            ),

            SizedBox(width: 16.w),

            /// -- ZIP Field
            Expanded(
              child: _buildInputField(
                label: 'ZIP',
                child: _buildTextInput(
                  controller: controller.zipController,
                  placeholder: 'Enter your ZIP',
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 20.h),

        /// -- Street Address
        _buildInputField(
          label: 'Street Address',
          child: _buildTextInput(
            controller: controller.streetAddressController,
            placeholder: 'Enter your street address',
          ),
        ),


        SizedBox(height: 20.h),

        /// -- Stripe Account ID
        _buildInputField(
          label: 'Stripe Account ID',
          child: _buildTextInput(
            controller: controller.stripeAccountIdController,
            placeholder: 'Enter your Stripe account ID',
          ),
        ),
      ],
    );
  }

  Widget _buildInputField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF565656),
            letterSpacing: -0.28,
          ),
        ),
        SizedBox(height: 8.h),
        child,
      ],
    );
  }

  Widget _buildTextInput({
    required TextEditingController controller,
    required String placeholder,
    TextInputType? keyboardType,
  }) {
    return Container(
      height: 60.h,
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAF6),
        borderRadius: BorderRadius.circular(84.r),
        border: Border.all(color: const Color(0xFFE2E1DC)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: getTextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF333333),
        ),
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF898989),
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 18.h,
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(AddressPaymentController controller) {
    return Column(
      children: [
        /// -- Save Information Button
        Obx(
          () => SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              onPressed: () {
                Get.to(() => BusinessInformationScreen());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE6FF2A),
                foregroundColor: const Color(0xFF0C4651),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.r),
                ),
              ),
              child: controller.isLoading.value
                  ? SizedBox(
                      width: 20.w,
                      height: 20.h,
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
                        color: const Color(0xFF0C4651),
                      ),
                    ),
            ),
          ),
        ),

        SizedBox(height: 16.h),

        /// -- Skip Button
        SizedBox(
          width: double.infinity,
          height: 48.h,
          child: OutlinedButton(
            onPressed: controller.skipInformation,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF0C4651),
              side: const BorderSide(color: Color(0xFF0C4651), width: 1),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30.r),
              ),
            ),
            child: Text(
              'Skip',
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0C4651),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
