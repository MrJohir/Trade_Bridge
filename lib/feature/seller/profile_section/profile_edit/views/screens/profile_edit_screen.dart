import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/profile_section/profile_edit/controllers/profile_edit_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/profile_edit/views/widgets/profile_edit_text_field_widget.dart';
import 'package:hamdann71/feature/seller/profile_section/profile_edit/views/widgets/profile_picture_widget.dart';


class ProfileEditScreen extends StatelessWidget {
  const ProfileEditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileEditController controller = Get.find<ProfileEditController>();

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.szW16),
          child: Form(
            key: controller.formKey,
            child: Column(
              children: [
                // app bar
                const CommonAppbar(
                  title: 'Edit Personal Info',
                  showBackButton: true,
                ),

                // scrollable content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      children: [
                        SizedBox(height: AppSizes.szH40),

                        // profile picture
                        Obx(
                          () => ProfilePictureWidget(
                            onEditTap: controller.changeProfilePicture,
                            imageUrl: controller.userAvatar.value,
                            selectedImageFile: controller.selectedImageFile.value,
                          ),
                        ),

                        SizedBox(height: AppSizes.szH40),
                        // name field
                        ProfileEditTextFieldWidget(
                          label: 'Name',
                          controller: controller.nameController,
                          validator: controller.validateName,
                          keyboardType: TextInputType.name,
                        ),

                        SizedBox(height: AppSizes.szH16),

                        // email field
                        ProfileEditTextFieldWidget(
                          label: 'Email',
                          controller: controller.emailController,
                          validator: controller.validateEmail,
                          keyboardType: TextInputType.emailAddress,
                          readOnly: true,
                        ),

                        SizedBox(height: AppSizes.szH16),

                        // phone field
                        // ProfileEditTextFieldWidget(
                        //   label: 'Phone Number',
                        //   controller: controller.phoneController,
                        //   validator: controller.validatePhone,
                        //   keyboardType: TextInputType.phone,
                        // ),

                        // SizedBox(height: AppSizes.szH16),

                        /// -- State Field
                        ProfileEditTextFieldWidget(
                          label: 'State',
                          controller: controller.stateController,
                          // validator: controller.validateState,
                          keyboardType: TextInputType.text,
                        ),

                        SizedBox(height: AppSizes.szH16),

                        /// -- City and ZIP Row
                        Row(
                          children: [
                            /// -- City Field
                            Expanded(
                              child: ProfileEditTextFieldWidget(
                                label: 'City',
                                controller: controller.cityController,
                                // validator: controller.validateCity,
                                keyboardType: TextInputType.text,
                              ),
                            ),

                            SizedBox(width: 16.w),

                            /// -- ZIP Field
                            Expanded(
                              child: ProfileEditTextFieldWidget(
                                label: 'ZIP',
                                controller: controller.zipController,
                                // validator: controller.validateZip,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: AppSizes.szH16),

                        /// -- Street Address
                        ProfileEditTextFieldWidget(
                          label: 'Street Address',
                          controller: controller.streetAddressController,
                          // validator: controller.validateAddress,
                          keyboardType: TextInputType.streetAddress,
                        ),

                        if (controller.isSeller) ...[

                          SizedBox(height: AppSizes.szH16),
                          
                          // Debug: Print controller value
                          Builder(
                            builder: (context) {
                              debugPrint('ProfileEditScreen - Building Stripe Account ID field');
                              debugPrint('ProfileEditScreen - isSeller: ${controller.isSeller}');
                              debugPrint('ProfileEditScreen - stripeAccountIdController.text: "${controller.stripeAccountIdController.text}"');
                              return const SizedBox.shrink();
                            },
                          ),
                          
                          ProfileEditTextFieldWidget(
                            label: 'Stripe Account ID',
                            controller: controller.stripeAccountIdController,
                            // validator: optional, sellers can leave empty
                            keyboardType: TextInputType.text,
                          ),
                          // SizedBox(height: AppSizes.szH16),

                          // ProfileEditTextFieldWidget(
                          //   label: 'Checkout Processing Channel ID',
                          //   controller:
                          //       controller.checkoutProcessingChannelIdController,
                          //   validator:
                          //       controller.validateCheckoutProcessingChannelId,
                          //   keyboardType: TextInputType.text,
                          // ),
                        ],

                        SizedBox(height: AppSizes.szH40),

                        // save button
                        Obx(
                          () => CommonButton(
                            text: controller.isLoading.value
                                ? 'Saving...'
                                : 'Save Changes',
                            onTap: controller.isLoading.value
                                ? () {}
                                : controller.saveChanges,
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
              ],
            ),
          ),
        ),
      ),
    );
  }


}
