import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/feature/buyer/checkout/controllers/checkout_controller.dart';
import 'package:hamdann71/feature/buyer/checkout/views/widget/checkout_text_field.dart';
import 'package:hamdann71/feature/buyer/checkout/views/widget/country_dropdown.dart';
import 'package:hamdann71/feature/buyer/checkout/models/checkout_item_model.dart';
import 'package:logger/logger.dart';

class CheckoutScreen extends StatelessWidget {
  final CheckoutData checkoutData;

  const CheckoutScreen({super.key, required this.checkoutData});

  @override
  Widget build(BuildContext context) {
    Logger().w(
      'Navigated to CheckoutScreen with ${checkoutData.items.length} items',
    );
    Logger().w('CheckoutScreen type: ${checkoutData.type}');
    Logger().w('CheckoutScreen total: ${checkoutData.totalAmount}');
    final controller = Get.put(CheckoutController());

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Form(
          key: controller.formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              // Custom App Bar
              _buildAppBar(),

              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 24.h),

                      // Contact Information Section
                      _buildContactInformation(controller),

                      SizedBox(height: 40.h),

                      // Shipping Address Section
                      _buildShippingAddress(controller),

                      SizedBox(height: 40.h),

                      // Action Buttons
                      _buildActionButtons(controller),

                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      height: 96.h,
      padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 16.h),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Title at the center
          Center(
            child: Text(
              'Check Out',
              style: getTextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.textColor,
              ),
            ),
          ),
          // Back Button at the left
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                width: 48.w,
                height: 48.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEFEFE),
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
                  color: AppColors.textColor,
                  size: 24.w,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInformation(CheckoutController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title
        Text(
          'Contact Information',
          style: getTextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: AppColors.textColor,
          ),
        ),
        SizedBox(height: 20.h),

        // Email Field
        CheckoutTextField(
          label: 'Email',
          controller: controller.emailController,
          validator: controller.validateEmail,
          keyboardType: TextInputType.emailAddress,
        ),
        SizedBox(height: 12.h),

        // Phone Field
        CheckoutTextField(
          label: 'Phone',
          controller: controller.phoneController,
          validator: controller.validatePhone,
          keyboardType: TextInputType.phone,
        ),
      ],
    );
  }

  Widget _buildShippingAddress(CheckoutController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title
        Text(
          'Shipping Address',
          style: getTextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: AppColors.textColor,
          ),
        ),
        SizedBox(height: 20.h),

        // Full Name Field
        CheckoutTextField(
          label: 'Full Name',
          controller: controller.fullNameController,
          validator: (value) => controller.validateRequired(value, 'Full Name'),
        ),
        SizedBox(height: 12.h),

        // Address Field
        CheckoutTextField(
          label: 'Address',
          controller: controller.addressController,
          validator: (value) => controller.validateRequired(value, 'Address'),
        ),
        SizedBox(height: 12.h),

        // Apartment Field
        CheckoutTextField(
          label: 'Apartment, Suite, etc.',
          controller: controller.apartmentController,
        ),
        SizedBox(height: 12.h),

        // City Field
        CheckoutTextField(
          label: 'City',
          controller: controller.cityController,
          validator: (value) =>
              controller.validateRequired(value, 'City'),
        ),
        SizedBox(height: 12.h),

        // Country Picker
        Obx(
          () => CountryDropdown(
            label: 'Country',
            selectedCountry: controller.selectedCountry.value,
            onChanged: controller.updateCountry,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(CheckoutController controller) {
    return Column(
      children: [
        // Continue to Payment Button
        Obx(
          () => CommonButton(
            text: 'Continue To Payment',
            onTap: controller.isLoading.value
                ? () {}
                : () => controller.createOrder(checkoutData: checkoutData),
            color: AppColors.primaryColor,
            textcolor: AppColors.buttontext,
            height: 48.h,
          ),
        ),
        SizedBox(height: 16.h),

        // Back to Cart Button
        CommonButton(
          text: 'Back To Cart',
          onTap: controller.backToCart,
          color: Colors.transparent,
          bordercolor: AppColors.buttontext,
          textcolor: AppColors.buttontext,
          height: 48.h,
        ),
      ],
    );
  }
}
