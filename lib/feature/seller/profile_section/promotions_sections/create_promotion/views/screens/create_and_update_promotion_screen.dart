import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import '../../controllers/create_and_update_promotion_controller.dart';
import '../../../promotion_details/model/summer_sale_details_model.dart';
import '../widgets/applicable_products_radio.dart';
import '../widgets/category_selection_widget.dart';
import '../widgets/image_upload_widget.dart';
import '../widgets/product_selection_widget.dart';
import '../widgets/promotion_dropdown.dart';
import '../widgets/promotion_text_field.dart';

/// create promotion screen for sellers
/// allows creating and managing promotions
class CreatePromotionScreen extends StatelessWidget {
  final bool isEdit;
  final SummerSaleDetailsModel? promotion;

  const CreatePromotionScreen({super.key, this.isEdit = false, this.promotion});

  @override
  Widget build(BuildContext context) {
    final controllerTag = isEdit
        ? 'edit_promotion_controller_${promotion?.id ?? 'new'}'
        : 'create_promotion_controller';
    if (Get.isRegistered<CreatePromotionController>(tag: controllerTag)) {
      Get.delete<CreatePromotionController>(tag: controllerTag);
    }
    final controller = Get.put(
      CreatePromotionController(initialPromotion: promotion, isEdit: isEdit),
      tag: controllerTag,
    );

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              // app bar
              CommonAppbar(
                title: isEdit ? 'Update Promotion' : 'Create Promotion',
                showBackButton: true,
              ),

              // content
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 24.h),

                      // image upload section
                      Obx(
                        () => ImageUploadWidget(
                          onTap: controller.selectImage,
                          imageFile: controller.selectedImageFile.value,
                          imagePath: controller.existingImageUrl.value,
                        ),
                      ),

                      SizedBox(height: 32.h),

                      // basic information section
                      _buildSectionTitle('Basic Information'),
                      SizedBox(height: 20.h),

                      PromotionTextField(
                        label: 'Promotion Name',
                        hintText:
                            'E.g., looking for 1000 units of Bluetooth headsets',
                        controller: controller.promotionNameController,
                      ),
                      SizedBox(height: 16.h),

                      Obx(
                        () => PromotionDropdown(
                          label: 'Promotion Type',
                          hintText: 'Select Promotion type',
                          selectedValue: controller.selectedPromotionType.value,
                          items: controller.promotionTypes,
                          onChanged: (value) {
                            if (value != null) {
                              controller.selectPromotionType(value);
                            }
                          },
                        ),
                      ),

                      SizedBox(height: 32.h),

                      // discount options section
                      _buildSectionTitle('Discount Options'),
                      SizedBox(height: 20.h),

                      PromotionTextField(
                        label: 'Discount Value',
                        hintText: 'AED 00',
                        controller: controller.discountValueController,
                        keyboardType: TextInputType.number,
                      ),
                      SizedBox(height: 16.h),

                      PromotionTextField(
                        label: 'Minimum Purchase',
                        hintText: 'AED 00',
                        controller: controller.minimumPurchaseController,
                        keyboardType: TextInputType.number,
                      ),

                      SizedBox(height: 32.h),

                      // applicable products section
                      Obx(
                        () => ApplicableProductsRadio(
                          selectedValue:
                              controller.selectedApplicableProducts.value,
                          onChanged: controller.selectApplicableProducts,
                        ),
                      ),

                      SizedBox(height: 16.h),

                      // product selection widget - only show for specific products
                      Obx(() {
                        if (controller.selectedApplicableProducts.value ==
                            'specificProducts') {
                          return ProductSelectionWidget(
                            products: controller.filteredProducts.toList(),
                            selectedProductIds: controller.selectedProductIds
                                .toSet(),
                            onProductToggle: controller.toggleProductSelection,
                            onSearchChanged: controller.filterProducts,
                            isLoading: controller.isFetchingProducts.value,
                            searchPlaceholder:
                                'Search and select products to include',
                          );
                        } else if (controller
                                .selectedApplicableProducts
                                .value ==
                            'productCategories') {
                          return CategorySelectionWidget(
                            categories: controller.categories.toList(),
                            selectedCategories: controller.selectedCategories
                                .toSet(),
                            onCategoryToggle:
                                controller.toggleCategorySelection,
                          );
                        }
                        return const SizedBox();
                      }),

                      SizedBox(height: 32.h),

                      // promotion schedule section
                      _buildSectionTitle('Promotion Schedule'),
                      SizedBox(height: 20.h),

                      PromotionTextField(
                        label: 'Start Date',
                        hintText: 'DD/MM/YYYY',
                        controller: controller.startDateController,
                        isReadOnly: true,
                        onTap: () => controller.selectStartDate(context),
                      ),
                      SizedBox(height: 16.h),

                      PromotionTextField(
                        label: 'End Date',
                        hintText: 'DD/MM/YYYY',
                        controller: controller.endDateController,
                        isReadOnly: true,
                        onTap: () => controller.selectEndDate(context),
                      ),

                      SizedBox(height: 32.h),

                      // terms and conditions section
                      _buildSectionTitle('Terms & Conditions'),
                      SizedBox(height: 16.h),

                      PromotionTextField(
                        label: 'Terms & Conditions (Optional)',
                        hintText:
                            'Enter any terms, conditions and restrictions apply for this promotion',
                        controller: controller.termsController,
                        maxLines: 5,
                      ),

                      SizedBox(height: 48.h),

                      // action buttons
                      Obx(() => _buildActionButtons(controller)),

                      SizedBox(height: 20.h),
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

  /// build section title widget
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: getTextStyle(
        fontSize: 18,
        color: const Color(0xff484848),
        fontWeight: FontWeight.w500,
      ),
    );
  }

  /// build action buttons
  Widget _buildActionButtons(CreatePromotionController controller) {
    final bool isLoading = controller.isLoading.value;
    final bool isEditMode = controller.isEdit;

    final String primaryDefaultText = isEditMode
        ? 'Update & Activate'
        : 'Publish Promotion';
    final String primaryLoadingText = isEditMode
        ? 'Updating...'
        : 'Publishing...';
    final String secondaryDefaultText = isEditMode
        ? 'Save as Draft'
        : 'Schedule';
    final String secondaryLoadingText = isEditMode
        ? 'Saving...'
        : 'Scheduling...';

    return Column(
      children: [
        _buildProgressButton(
          isLoading: isLoading,
          defaultText: primaryDefaultText,
          loadingText: primaryLoadingText,
          onPressed: () => controller.publishPromotion(),
          color: AppColors.primaryColor,
          textColor: AppColors.buttontext,
        ),
        SizedBox(height: 16.h),
        _buildProgressButton(
          isLoading: isLoading,
          defaultText: secondaryDefaultText,
          loadingText: secondaryLoadingText,
          onPressed: () => controller.schedulePromotion(),
          color: Colors.transparent,
          borderColor: AppColors.buttontext,
          textColor: AppColors.buttontext,
        ),
      ],
    );
  }

  Widget _buildProgressButton({
    required bool isLoading,
    required String defaultText,
    required String loadingText,
    required VoidCallback onPressed,
    required Color color,
    Color? borderColor,
    required Color textColor,
    Color? progressColor,
  }) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Opacity(
          opacity: isLoading ? 0.6 : 1,
          child: CommonButton(
            text: isLoading ? loadingText : defaultText,
            onTap: isLoading ? () {} : onPressed,
            color: color,
            bordercolor: borderColor,
            textcolor: textColor,
          ),
        ),
        if (isLoading)
          SizedBox(
            height: 18.w,
            width: 18.w,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                progressColor ?? textColor,
              ),
            ),
          ),
      ],
    );
  }
}
