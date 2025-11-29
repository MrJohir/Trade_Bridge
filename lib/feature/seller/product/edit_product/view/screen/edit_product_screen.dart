// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/common_widgets/common_text_feild.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/product/add_product/view/widgets/color_selection_widgets.dart';
import 'package:hamdann71/feature/seller/product/add_product/view/widgets/size_selection_widgets.dart';
import 'package:hamdann71/feature/seller/product/edit_product/controller/edit_product_api_controller.dart';
import 'package:hamdann71/feature/seller/product/edit_product/controller/edit_product_controller.dart';
import 'package:hamdann71/feature/seller/product/edit_product/view/widgets/edit_image_upload_widget.dart';
import 'package:hamdann71/feature/seller/product/product_details/controller/seller_product_detail_controller.dart';
import 'package:hamdann71/feature/seller/product/product_details/model/seller_product_detail_model.dart';
import 'package:hamdann71/feature/seller/product/product_home/controller/seller_product_controller.dart';

class EditProductScreen extends StatefulWidget {
  const EditProductScreen({super.key, required this.product});

  final SellerProductDetailModel product;

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  late final EditProductController controller;
  late final EditProductApiController apiController;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<EditProductController>()) {
      Get.delete<EditProductController>();
    }
    controller = Get.put(EditProductController(widget.product));

    if (Get.isRegistered<EditProductApiController>()) {
      Get.delete<EditProductApiController>();
    }
    apiController = Get.put(EditProductApiController());
  }

  @override
  void dispose() {
    if (Get.isRegistered<EditProductController>()) {
      Get.delete<EditProductController>();
    }
    if (Get.isRegistered<EditProductApiController>()) {
      Get.delete<EditProductApiController>();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              CommonAppbar(title: 'Edit Product', showBackButton: true),
              SizedBox(height: 16.h),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EditImageUploadWidget(controller: controller),
                      SizedBox(height: 20.h),
                      _buildSectionHeader('Product Information'),
                      SizedBox(height: 32.h),
                      _buildFieldWithLabel(
                        'Product Name',
                        CommonTextFeild(
                          controller: controller.productNameController,
                          hintText: 'Your product name',
                          fillColor: Colors.white,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Row(
                        children: [
                          Expanded(
                            child: _buildFieldWithLabel(
                              'Product Category',
                              Obx(
                                () => DropdownButtonFormField<String>(
                                  initialValue: controller.selectedCategory.value,
                                  itemHeight: 56.0,
                                  decoration: _dropdownDecoration(),
                                  items: controller.categories
                                      .map(
                                        (category) => DropdownMenuItem(
                                          value: category,
                                          child: Text(category),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    controller.setCategory(value);
                                  },
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: _buildFieldWithLabel(
                              'SKU No',
                              CommonTextFeild(
                                controller: controller.skuController,
                                hintText: 'Enter SKU no',
                                fillColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),
                      Row(
                        children: [
                          Expanded(
                            child: _buildFieldWithLabel(
                              'Brand',
                              CommonTextFeild(
                                controller: controller.brandController,
                                hintText: 'Brand name',
                                fillColor: Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: _buildFieldWithLabel(
                              'Gender',
                              Obx(
                                () => DropdownButtonFormField<String>(
                                  initialValue: controller.selectedGender.value,
                                  decoration: _dropdownDecoration(),
                                  items: controller.genders
                                      .map(
                                        (gender) => DropdownMenuItem(
                                          value: gender,
                                          child: Text(gender),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    controller.setGender(value);
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 40.h),
                      Text(
                        'Select size (if available)',
                        style: getTextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.black56,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      SizedBox(
                        height: 42.h,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: controller.sizes.length,
                          separatorBuilder: (_, __) => 10.horizontalSpace,
                          itemBuilder: (context, index) {
                            final size = controller.sizes[index];
                            return Obx(
                              () => ProductSize(
                                onTap: () => controller.selectSize(size),
                                size: size,
                                isSelected: controller.selectedSizes.contains(
                                  size,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: 40.h),
                      Text(
                        'Select Color (if available)',
                        style: getTextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.gray66,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      SizedBox(
                        height: 50.h,
                        child: SelectColor(
                          colorOptions: controller.colorOptions,
                          selectedColors: controller.selectedColors,
                          onToggle: controller.selectColor,
                        ),
                      ),
                      SizedBox(height: 40.h),
                      _buildFieldWithLabel(
                        'Product Description',
                        CommonTextFeild(
                          controller: controller.descriptionController,
                          hintText: 'Your product description',
                          redius: 12,
                          maxlines: 5,
                          fillColor: Colors.white,
                        ),
                      ),
                      SizedBox(height: 40.h),
                      _buildSectionHeader('Quantity & Pricing'),
                      SizedBox(height: 20.h),
                      Row(
                        children: [
                          Expanded(
                            child: _buildFieldWithLabel(
                              'Total Product Quantity',
                              CommonTextFeild(
                                controller: controller.quantityController,
                                hintText: 'Enter quantity',
                                keyboardType: TextInputType.number,
                                fillColor: Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: _buildFieldWithLabel(
                              'Price Per Unit',
                              CommonTextFeild(
                                controller: controller.priceController,
                                hintText: 'Enter price',
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                fillColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 32.h),
                      Obx(
                        () => CommonButton(
                          text: apiController.isLoading.value
                              ? 'Updating...'
                              : 'Save Changes',
                          onTap: () {
                            if (!apiController.isLoading.value) {
                              _handleUpdate();
                            }
                          },
                        ),
                      ),
                      SizedBox(height: 16.h),
                      CommonButton(
                        text: 'Cancel',
                        onTap: () => Get.back(),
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

  InputDecoration _dropdownDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(40),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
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

  Future<void> _handleUpdate() async {
    final response = await apiController.updateProduct(
      productId: controller.productId,
      fields: controller.buildRequestFields(),
      sizes: controller.selectedSizes.toList(),
      colors: controller.selectedColors.toList(),
      mainImage: controller.newMainImage.value,
      galleryImages: controller.newGalleryImages.isEmpty
          ? null
          : controller.newGalleryImages.toList(),
    );

    if (!response.isSuccess) {
      Get.snackbar('Error', response.errorMessage);
      return;
    }

    Map<String, dynamic>? payload;
    final data = response.responseData;
    if (data is Map<String, dynamic>) {
      if (data['data'] is Map<String, dynamic>) {
        payload = Map<String, dynamic>.from(data['data']);
      } else {
        payload = Map<String, dynamic>.from(data);
      }
    }

    if (payload != null) {
      if (Get.isRegistered<SellerProductDetailController>(
        tag: controller.productId,
      )) {
        Get.find<SellerProductDetailController>(
          tag: controller.productId,
        ).applyProductUpdate(payload);
      }

      if (Get.isRegistered<SellerProductController>()) {
        final sellerController = Get.find<SellerProductController>();
        sellerController.addOrUpdateProduct(payload);
      }
    } else {
      if (Get.isRegistered<SellerProductDetailController>(
        tag: controller.productId,
      )) {
        await Get.find<SellerProductDetailController>(
          tag: controller.productId,
        ).fetchProductDetails();
      }
      if (Get.isRegistered<SellerProductController>()) {
        await Get.find<SellerProductController>().fetchSellerProducts();
      }
    }

    Navigator.of(context).pop();
  }
}
