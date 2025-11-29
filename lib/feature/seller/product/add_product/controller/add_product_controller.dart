import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ProductController extends GetxController {
  static ProductController get instance => Get.find();
  
  final ImagePicker _picker = ImagePicker();

  // Text Controllers
  final TextEditingController productNameController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();
  final TextEditingController skuController = TextEditingController();
  final TextEditingController brandController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController genderController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController moqController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController attributeController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();

  // Selections
  RxList<String> selectedSizes = <String>[].obs;
  RxList<String> selectedColors = <String>[].obs; // Color names
  RxList<String> selectedVariants = <String>[].obs;

  // Images
  Rxn<File> selectedImage = Rxn<File>(); // Main image
  RxList<File> selectedImages = <File>[].obs; // Additional images

  // Color options for UI display
  // Color options for UI display using hex codes as keys
  final Map<String, Color> colorOptions = {
    '#FF0000': Colors.red,
    '#008000': Colors.green,
    '#0000FF': Colors.blue,
    '#FFA500': Colors.orange,
    '#000000': Colors.black,
    '#800080': Colors.purple,
    '#FFFF00': Colors.yellow,
    '#FFC0CB': Colors.pink,
    '#A52A2A': Colors.brown,
    '#808080': Colors.grey,
  };
  // List of categories
  final RxList<String> categories =
      <String>['Fashion', 'Food', 'Beauty', 'Perfume'].obs;
  // Gender options
  final List<String> genders = ["male", "female"];

  // Selected category (observable)
  var selectedCategory = RxnString();
  var selectedGender = RxnString();
  // Size options
  final List<String> sizes = ['S', 'M', 'L', 'XL', 'XXL'];

  // ------------------- Selection Methods -------------------

  void selectSize(String size) {
    if (selectedSizes.contains(size)) {
      selectedSizes.remove(size);
    } else {
      selectedSizes.add(size);
    }
  }

  void setGender(String? value) {
    selectedGender.value = value;
    genderController.text = value ?? '';
  }

  void selectColor(String hex) {
    if (selectedColors.contains(hex)) {
      selectedColors.remove(hex);
    } else {
      selectedColors.add(hex);
    }
  }

  void selectVariant(String variant) {
    if (selectedVariants.contains(variant)) {
      selectedVariants.remove(variant);
    } else {
      selectedVariants.add(variant);
    }
  }

  // ------------------- Category Methods -------------------
  void setCategory(String? value) {
    selectedCategory.value = value;
    categoryController.text = value ?? '';
  }

  void setAvailableCategories(List<String> values) {
    final uniqueValues = values
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList();

    if (uniqueValues.isEmpty) return;

    final currentSelection = selectedCategory.value;
    categories
      ..clear()
      ..addAll(uniqueValues);

    if (currentSelection != null &&
        currentSelection.isNotEmpty &&
        uniqueValues.contains(currentSelection)) {
      return;
    }

    if (currentSelection != null && currentSelection.isNotEmpty) {
      selectedCategory.value = null;
      categoryController.clear();
    }
  }
  // ------------------- Image Methods -------------------

  /// Pick main image
  Future<void> pickMainImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      selectedImage.value = File(image.path);
    }
  }

  /// Pick multiple additional images
  Future<void> pickMultipleImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      selectedImages.addAll(images.map((e) => File(e.path)));
    }
  }

  // Remove a selected additional image
  void removeImage(int index) {
    if (index >= 0 && index < selectedImages.length) {
      selectedImages.removeAt(index);
    }
  }

  // ------------------- Form Methods -------------------

  void saveProduct() {
    Get.snackbar(
      'Success',
      'Product saved successfully!',
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  void clearForm() {
    productNameController.clear();
    categoryController.clear();
    skuController.clear();
    brandController.clear();
    weightController.clear();
    genderController.clear();
    descriptionController.clear();
    moqController.clear();
    quantityController.clear();
    priceController.clear();
    attributeController.clear();
    detailsController.clear();
    selectedSizes.clear();
    selectedColors.clear();
    selectedVariants.clear();
    selectedImage.value = null;
    selectedImages.clear();
  }

  @override
  void onClose() {
    productNameController.dispose();
    categoryController.dispose();
    skuController.dispose();
    brandController.dispose();
    weightController.dispose();
    genderController.dispose();
    descriptionController.dispose();
    moqController.dispose();
    quantityController.dispose();
    priceController.dispose();
    attributeController.dispose();
    detailsController.dispose();
    super.onClose();
  }
}
