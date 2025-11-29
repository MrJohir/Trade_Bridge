import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:hamdann71/feature/seller/product/add_product/controller/add_product_controller.dart';
import 'package:hamdann71/feature/seller/product/product_details/model/seller_product_detail_model.dart';
import 'package:image_picker/image_picker.dart';

class EditProductController extends ProductController {
  EditProductController(this.product)
    : productId = product.id,
      _initialProduct = product;

  final SellerProductDetailModel product;
  final String productId;
  final SellerProductDetailModel _initialProduct;

  final ImagePicker _picker = ImagePicker();

  final RxList<String> existingImages = <String>[].obs;
  final RxList<File> newGalleryImages = <File>[].obs;
  final Rxn<File> newMainImage = Rxn<File>();

  @override
  void onInit() {
    super.onInit();
    _hydrateFromProduct();
  }

  void _hydrateFromProduct() {
    final data = _initialProduct;

    productNameController.text = data.name;
    categoryController.text = data.category;
    skuController.text = data.sku;
    brandController.text = data.brand;
    genderController.text = data.gender;
    descriptionController.text = data.description;
    quantityController.text = data.quantity.toString();
    priceController.text = data.price.toString();
    weightController.text = data.raw['weight'] != null
        ? data.raw['weight'].toString()
        : '';

    selectedCategory.value = categories.contains(data.category)
        ? data.category
        : null;
    selectedGender.value = genders.contains(data.gender) ? data.gender : null;

    selectedSizes.assignAll(
      (data.availableSizes)
          .map((size) => size.trim())
          .where((size) => size.isNotEmpty)
          .toList(),
    );

    selectedColors.assignAll(
      (data.availableColors)
          .map((hex) => hex.trim())
          .where((hex) => hex.isNotEmpty)
          .toList(),
    );

    existingImages.assignAll(data.images);
    selectedImage.value = null;
    selectedImages.clear();
  }

  @override
  Future<void> pickMainImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      newMainImage.value = File(image.path);
    }
  }

  void removeNewMainImage() {
    newMainImage.value = null;
  }

  Future<void> pickGalleryImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      newGalleryImages.addAll(images.map((e) => File(e.path)));
    }
  }

  void removeGalleryImage(int index) {
    if (index >= 0 && index < newGalleryImages.length) {
      newGalleryImages.removeAt(index);
    }
  }

  Map<String, String> buildRequestFields() {
    final requestFields = {
      'name': productNameController.text.trim(),
      'sku': skuController.text.trim(),
      'category': categoryController.text.trim(),
      'brand': brandController.text.trim(),
      'weight': weightController.text.trim(),
      'gender': genderController.text.trim(),
      'description': descriptionController.text.trim(),
      'price': priceController.text.trim(),
      'quantity': quantityController.text.trim(),
    };
    debugPrint('[EditProductController] buildRequestFields -> $requestFields');
    debugPrint(
      '[EditProductController] selectedSizes -> ${selectedSizes.toList()}',
    );
    debugPrint(
      '[EditProductController] selectedColors -> ${selectedColors.toList()}',
    );
    return requestFields;
  }

  @override
  void onClose() {
    newMainImage.value = null;
    newGalleryImages.clear();
    existingImages.clear();
    super.onClose();
  }
}
