import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/common_widgets/common_text_feild.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

import 'package:hamdann71/feature/seller/product/add_product/controller/add_product_api_controller.dart';
import 'package:hamdann71/feature/seller/product/add_product/controller/add_product_category_controller.dart';

import 'package:hamdann71/feature/seller/product/add_product/controller/add_product_controller.dart';
import 'package:hamdann71/feature/seller/product/add_product/controller/productfeild_controller.dart';
import 'package:hamdann71/feature/seller/product/add_product/view/widgets/add_more_quantity_price.dart';
import 'package:hamdann71/feature/seller/product/add_product/view/widgets/color_selection_widgets.dart';
import 'package:hamdann71/feature/seller/product/add_product/view/widgets/image_upload_widgets.dart';
import 'package:hamdann71/feature/seller/product/add_product/view/widgets/size_selection_widgets.dart';


import 'package:hamdann71/feature/seller/product/product_details/view/screens/seller_product_detail_screen.dart';
import 'package:hamdann71/feature/seller/product/product_home/controller/seller_product_controller.dart';

class AddProductScreen extends StatelessWidget {
  const AddProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProductController controller = Get.find<ProductController>();
    final AddProductApiController addProductApiController = Get.find<AddProductApiController>();
    final ProductFieldController fieldController = Get.find<ProductFieldController>();
    final AddProductCategoryController categoryController = Get.find<AddProductCategoryController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              CommonAppbar(title: 'Add New Product', showBackButton: true),
              SizedBox(height: 16.h),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image Upload Section
                      ImageUploadWidget(),
                      SizedBox(height: 20.h),

                      // Product Information Section
                      _buildSectionHeader('Product Information'),
                      SizedBox(height: 32.h),

                      // Product Name
                      _buildFieldWithLabel(
                        'Product Name',
                        CommonTextFeild(
                          fillColor: Colors.white,
                          controller: controller.productNameController,
                          hintText: 'Your product name',
                        ),
                      ),
                      SizedBox(height: 20.h),

                      // Category and SKU Row
                      Row(
                        children: [
                          Expanded(
                            child: _buildFieldWithLabel(
                              'Product Category',
                              Obx(() {
                                final selected = controller
                                    .selectedCategory.value ?? '';
                                final displayText = selected.isEmpty
                                    ? 'Select category'
                                    : selected;
                                return GestureDetector(
                                  onTap: () {
                                    FocusScope.of(context).unfocus();
                                    if (categoryController.categories.isEmpty &&
                                        !categoryController.isLoading.value) {
                                      categoryController.fetchCategories();
                                    }
                                    _showCategoryBottomSheet(
                                      context: context,
                                      categoryController: categoryController,
                                      productController: controller,
                                    );
                                  },
                                  child: Container(
                                    height: 52.h,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 12.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(40),
                                      border: Border.all(
                                        color: Colors.grey.withValues(
                                          alpha: 0.5,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            displayText,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: getTextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w400,
                                              color: selected.isEmpty
                                                  ? const Color(0xFF898A8E)
                                                  : AppColors.black1F,
                                            ),
                                          ),
                                        ),
                                        const Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          color: Color(0xFF898A8E),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: _buildFieldWithLabel(
                              'SKU No',
                              CommonTextFeild(
                                fillColor: Colors.white,
                                controller: controller.skuController,
                                hintText: 'Enter SkU no',
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),

                      // Brand, Weight, Gender Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: _buildFieldWithLabel(
                              'Brand',
                              CommonTextFeild(
                                fillColor: Colors.white,
                                controller: controller.brandController,
                                hintText: 'Brand name',
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: _buildFieldWithLabel(
                              'Weight',
                              CommonTextFeild(
                                fillColor: Colors.white,
                                controller: controller.weightController,
                                hintText: 'Product weight',
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: _buildFieldWithLabel(
                              'Gender',
                              Obx(() {
                                return DropdownButtonFormField<String>(
                                  initialValue: controller.selectedGender.value,
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: Colors.white,
                                    hintText: 'Gender',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(40),
                                      borderSide: BorderSide.none,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 14,
                                    ),
                                  ),
                                  items: controller.genders.map((
                                    String gender,
                                  ) {
                                    return DropdownMenuItem<String>(
                                      value: gender,
                                      child: Text(gender),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    controller.setGender(value);
                                  },
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 40.h),

                      // Size Selection - Only wrap in Obx
                      Text(
                        'Select size (if avaivable)',
                        style: getTextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.black56,
                        ),
                      ),
                      20.verticalSpace,
                      SizedBox(
                        height: 42.h,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: controller.sizes.length,
                          separatorBuilder: (_, __) => 10.horizontalSpace,
                          itemBuilder: (context, index) {
                            final size = controller.sizes[index];
                            return Obx(() {
                              final isSelected = controller.selectedSizes
                                  .contains(size);

                              return ProductSize(
                                onTap: () => controller.selectSize(size),
                                size: size,
                                isSelected: isSelected,
                              );
                            });
                          },
                        ),
                      ),

                      SizedBox(height: 40.h),

                      // Color Selection - Only wrap in Obx
                      Text(
                        'Select Color (if avaivable)',
                        style: getTextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.gray66,
                        ),
                      ),
                      10.verticalSpace,
                      SizedBox(
                        height: 50.h,
                        child: SelectColor(
                          colorOptions: controller.colorOptions,
                          selectedColors: controller.selectedColors,
                          onToggle: controller.selectColor,
                        ),
                      ),
                      SizedBox(height: 40.h),

                      // Description Section
                      _buildFieldWithLabel(
                        'Product Description',
                        CommonTextFeild(
                          controller: controller.descriptionController,
                          hintText: 'Your product description',
                          redius: 12,
                          maxlines: 5,
                        ),
                      ),
                      SizedBox(height: 40.h),

                      // Quantity & Pricing Section
                      _buildSectionHeader('Quantity & Pricing'),
                      SizedBox(height: 20.h),

                      // MOQ and Total Quantity Row
                      Row(
                        children: [
                          Expanded(
                            child: _buildFieldWithLabel(
                              'MOQ ( If any)',
                              CommonTextFeild(
                                controller: controller.moqController,
                                hintText: 'Enter MOQ',
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: _buildFieldWithLabel(
                              'Total product Quantity',
                              CommonTextFeild(
                                controller: controller.quantityController,
                                hintText: 'Enter quantity',
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),

                      // Price Per Unit
                      _buildFieldWithLabel(
                        'Price Per Unit',
                        CommonTextFeild(
                          controller: controller.priceController,
                          hintText: 'Enter price',
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ),
                      SizedBox(height: 32.h),

                      AddMoreQuantityPrice(),
                      20.verticalSpace,
                      Obx(() {
                        return CommonButton(
                          text: addProductApiController.isLoading.value
                              ? 'Saving...'
                              : 'Save Changes',
                          onTap: () async {
                            // Collect product text field values
                            String name = controller.productNameController.text;
                            String sku = controller.skuController.text;
                            String category =
                                controller.categoryController.text;
                            String brand = controller.brandController.text;
                            String gender = controller.genderController.text;
                            String description =
                                controller.descriptionController.text;
                            String price = controller.priceController.text;
                            String quantity =
                                controller.quantityController.text;

                            // Combine main + additional images
                            List<File> allImages = [];
                            if (controller.selectedImage.value != null) {
                              allImages.add(controller.selectedImage.value!);
                            }
                            allImages.addAll(controller.selectedImages);

                            // Collect dynamic quantity-price pairs
                            List<Map<String, String>> quantityPriceData = [];
                            for (
                              int i = 0;
                              i < fieldController.quantityControllers.length;
                              i++
                            ) {
                              String qty = fieldController
                                  .quantityControllers[i]
                                  .text
                                  .trim();
                              String priceVal = fieldController
                                  .priceControllers[i]
                                  .text
                                  .trim();
                              if (qty.isNotEmpty && priceVal.isNotEmpty) {
                                quantityPriceData.add({
                                  'quantity': qty,
                                  'price': priceVal,
                                });
                              }
                            }

                            // Debug print to verify
                            debugPrint(
                              "Quantity-Price List: $quantityPriceData",
                            );

                            // ✅ Now pass to API
                            final createdProductId =
                                await addProductApiController.createProduct(
                                  name: name,
                                  sku: sku,
                                  category: category,
                                  brand: brand,
                                  gender: gender,
                                  availableSizes: controller
                                      .selectedSizes, // pass List<String>
                                  availableColors: controller
                                      .selectedColors, // pass List<String>
                                  description: description,
                                  price: price,
                                  quantity: quantity,
                                  imageFiles: allImages,
                                  // optionally pass quantityPriceData if backend supports
                                );

                            if (createdProductId != null &&
                                createdProductId.isNotEmpty) {
                              if (Get.isRegistered<SellerProductController>()) {
                                await Get.find<SellerProductController>()
                                    .fetchSellerProducts();
                              }
                              Get.to(
                                () => SellerProductDetailScreen(
                                  productId: createdProductId,
                                ),
                              );
                            }
                          },
                        );
                      }),
                      SizedBox(height: 16.h),
                      CommonButton(
                        text: 'Cancel',
                        onTap: () {
                          controller.clearForm();
                          Get.back();
                        },
                        color: Colors.white,
                        textcolor: AppColors.buttontext,
                        bordercolor: AppColors.buttontext,
                      ),
                      SizedBox(height: 32.h),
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

  void _showCategoryBottomSheet({
    required BuildContext context,
    required AddProductCategoryController categoryController,
    required ProductController productController,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24.r),
        ),
      ),
      builder: (sheetContext) {
        final double sheetHeight =
            MediaQuery.of(sheetContext).size.height * 0.6;
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 16.w,
              right: 16.w,
              top: 16.h,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16.h,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.borderGray,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                16.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Select Category',
                        style: getTextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.black1F,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: categoryController.fetchCategories,
                      icon: const Icon(Icons.refresh_rounded),
                      tooltip: 'Refresh categories',
                    ),
                  ],
                ),
                12.verticalSpace,
                SizedBox(
                  height: sheetHeight,
                  child: Obx(() {
                    if (categoryController.isLoading.value) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (categoryController.errorMessage.value.isNotEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: AppColors.red2A,
                              size: 32.r,
                            ),
                            12.verticalSpace,
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Text(
                                categoryController.errorMessage.value,
                                textAlign: TextAlign.center,
                                style: getTextStyle(
                                  fontSize: 14,
                                  color: AppColors.gray66,
                                ),
                              ),
                            ),
                            16.verticalSpace,
                            ElevatedButton(
                              onPressed: categoryController.fetchCategories,
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      );
                    }

                    if (categoryController.categories.isEmpty) {
                      return Center(
                        child: Text(
                          'No categories available.',
                          style: getTextStyle(
                            fontSize: 14,
                            color: AppColors.gray66,
                          ),
                        ),
                      );
                    }

                    final selectedValue =
                        productController.selectedCategory.value ?? '';

                    return ListView.separated(
                      itemCount: categoryController.categories.length,
                      separatorBuilder: (_, __) => const Divider(height: 0),
                      itemBuilder: (_, index) {
                        final category =
                            categoryController.categories[index];
                        final bool isSelected =
                            category.name == selectedValue;

                        return ListTile(
                          onTap: () {
                            productController.setCategory(category.name);
                            Navigator.of(sheetContext).pop();
                          },
                          title: Text(
                            category.name,
                            style: getTextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.black1F,
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(
                                  Icons.check_circle,
                                  color: AppColors.purple2A,
                                )
                              : null,
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: getTextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        color: AppColors.black2424,
        height: 1.3,
      ),
    );
  }

  Widget _buildFieldWithLabel(String label, Widget field) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: getTextStyle(
            fontSize: 14,
            color: AppColors.gray8E,
            letterSpacing: -0.28,
          ),
        ),
        SizedBox(height: 10.h),
        field,
      ],
    );
  }
}
