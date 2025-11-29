import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/profile_section/profile_edit/views/widgets/profile_edit_text_field_widget.dart';
import 'package:hamdann71/feature/seller/profile_section/profile_edit/views/widgets/profile_picture_widget.dart';
import 'package:hamdann71/feature/seller/profile_section/store_information/controllers/store_information_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/store_information/views/widgets/store_description_text_field_widget.dart';

class StoreInformationScreen extends StatelessWidget {
  const StoreInformationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final StoreInformationController controller = Get.put(
      StoreInformationController(),
    );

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
                  title: 'Store Information',
                  showBackButton: true,
                ),

                SizedBox(height: AppSizes.szH20),

                // scrollable content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      children: [
                        // store photo
                        Obx(
                          () => ProfilePictureWidget(
                            onEditTap: controller.changeStorePhoto,
                            imageUrl: controller.storeImageUrl.value,
                            selectedImageFile:
                                controller.selectedImageFile.value,
                          ),
                        ),

                        SizedBox(height: AppSizes.szH30),
                        // store name field
                        ProfileEditTextFieldWidget(
                          label: 'Store Name',
                          controller: controller.storeNameController,
                          validator: controller.validateStoreName,
                          keyboardType: TextInputType.text,
                        ),

                        SizedBox(height: AppSizes.szH16),

                        // store description field
                        StoreDescriptionTextFieldWidget(
                          label: 'Store Description',
                          controller: controller.storeDescriptionController,
                          validator: controller.validateStoreDescription,
                          // height: 158,
                        ),

                        // SizedBox(height: AppSizes.szH16),

                        // // store website field
                        // ProfileEditTextFieldWidget(
                        //   label: 'Store Website/Links (optional)',
                        //   controller: controller.storeWebsiteController,
                        //   // validator: controller.validateStoreWebsite,
                        //   keyboardType: TextInputType.url,
                        // ),

                        // SizedBox(height: AppSizes.szH16),

                        // // Store Address field
                        // ProfileEditTextFieldWidget(
                        //   label: 'Store Address (optional)',
                        //   controller: controller.storeAddressController,
                        //   validator: controller.validateStoreAddress,
                        //   keyboardType: TextInputType.streetAddress,
                        // ),

                        SizedBox(height: AppSizes.szH40),

                        // save button
                        Obx(
                          () => CommonButton(
                            text: controller.isLoading.value
                                ? 'Saving...'
                                : 'Save Changes',
                            onTap: controller.isLoading.value
                                ? () {}
                                : controller.updateStoreInformation,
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
