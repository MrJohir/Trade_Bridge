import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/profile_section/payment_method/controllers/seller_payment_method_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/profile_edit/views/widgets/profile_edit_text_field_widget.dart';

class SellerPaymentMethodScreen extends StatelessWidget {
  SellerPaymentMethodScreen({super.key});

  final SellerPaymentMethodController controller = Get.put(
    SellerPaymentMethodController(),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.szW16),
          child: Form(
            key: controller.formKey,
            child: Column(
              children: [
                const CommonAppbar(
                  title: 'Payment Method',
                  showBackButton: true,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: AppSizes.szH32),
                        Text(
                          'Checkout.com Credentials',
                          style: TextStyle(
                            fontSize: AppSizes.font20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textColor,
                          ),
                        ),
                        SizedBox(height: AppSizes.szH12),
                        Text(
                          'Provide the secret key and processing channel ID from your Checkout.com dashboard. These credentials securely connect your store to process payments.',
                          style: TextStyle(
                            fontSize: AppSizes.font14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.subtitle89,
                            height: 1.5,
                          ),
                        ),
                        SizedBox(height: AppSizes.szH28),
                        ProfileEditTextFieldWidget(
                          label: 'Checkout Secret Key',
                          controller: controller.checkoutSecretKeyController,
                          // validator: controller.validateSecretKey,
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Format: sk_sbox_xxxxxxxxxxxxxxxxxxxxxxxx',
                          style: TextStyle(
                            fontSize: AppSizes.font12,
                            color: AppColors.subtitle89,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        SizedBox(height: AppSizes.szH16),
                        ProfileEditTextFieldWidget(
                          label: 'Checkout Processing Channel ID',
                          controller:
                              controller.checkoutProcessingChannelIdController,
                          // validator: controller.validateChannelId,
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Format: pc_noesrdgggxuepfin7z73pquvl4',
                          style: TextStyle(
                            fontSize: AppSizes.font12,
                            color: AppColors.subtitle89,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        SizedBox(height: AppSizes.szH40),
                      ],
                    ),
                  ),
                ),
                Obx(
                  () => CommonButton(
                    text: controller.isSubmitting.value
                        ? 'Updating...'
                        : 'Save Payment Settings',
                    onTap: controller.isSubmitting.value
                        ? () {}
                        : controller.submitPaymentCredentials,
                    height: AppSizes.szH48,
                    color: AppColors.primaryColor,
                    textcolor: AppColors.buttontext,
                  ),
                ),
                SizedBox(height: AppSizes.szH20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
