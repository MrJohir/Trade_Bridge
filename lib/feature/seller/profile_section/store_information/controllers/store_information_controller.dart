import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/seller/profile_section/profile/controllers/profile_controller.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class StoreInformationController extends GetxController {
  // text editing controllers
  final TextEditingController storeNameController = TextEditingController();
  final TextEditingController storeDescriptionController = TextEditingController();


  // form key for validation
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // loading state
  var isLoading = false.obs;

  // Selected image file for store photo
  final Rx<File?> selectedImageFile = Rx<File?>(null);

  // Store image URL from API
  final RxString storeImageUrl = ''.obs;

  // Image picker instance
  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    // Initialize with data passed from profile screen
    _initializeStoreData();
  }

  /// Initialize store data from arguments
  void _initializeStoreData() {
    // Get data from arguments passed from profile screen
    final arguments = Get.arguments as Map<String, dynamic>?;

    AppLoggerHelper.debug('StoreInformationController - Received arguments: $arguments');

    if (arguments != null) {
      // Extract store information from arguments
      storeNameController.text = arguments['storeName']?.toString() ?? '';
      storeDescriptionController.text = arguments['storeDescription']?.toString() ?? '';
      storeImageUrl.value = arguments['storeImageUrl']?.toString() ?? '';

      AppLoggerHelper.debug('StoreInformationController - Data initialized:');
      AppLoggerHelper.debug('Store Name: "${storeNameController.text}"');
      AppLoggerHelper.debug('Store Description: "${storeDescriptionController.text}"');
      AppLoggerHelper.debug('Store Image URL: "${storeImageUrl.value}"');
    } else {
      AppLoggerHelper.warning('StoreInformationController - No arguments received');
    }
  }

  /// Update store information via PUT API
  Future<void> updateStoreInformation() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final String? userId = StorageService.userId;
    final String? token = StorageService.token;

    if (userId == null || token == null) {
      EasyLoading.showError('Authentication error. Please login again.');
      return;
    }

    isLoading.value = true;

    try {
      // Prepare store data
      Map<String, dynamic> storeData = {
        'businessName': storeNameController.text.trim(),
        'businessDescription': storeDescriptionController.text.trim(),
      };

      // Add optional fields only if they have values
  

      AppLoggerHelper.debug('Store data to update: $storeData');

      // Prepare files for multipart request
      List<http.MultipartFile> files = [];
      if (selectedImageFile.value != null) {
        final imageFile = await http.MultipartFile.fromPath(
          'businessLogo',
          selectedImageFile.value!.path,
        );
        files.add(imageFile);
        AppLoggerHelper.debug('Adding store image to upload');
      }

      // Make API call
      final networkCaller = NetworkCaller();
      final url = ApiConstant.baseUrl + ApiConstant.updateStoreInfo(userId);

      // Use multipart request if there's an image, otherwise use regular PUT
      final response = files.isNotEmpty
          ? await networkCaller.multipartRequest(
              url,
              method: 'PUT',
              fields: storeData,
              files: files,
              token: 'Bearer $token',
            )
          : await networkCaller.putRequest(
              url,
              body: storeData,
              token: token,
            );

      isLoading.value = false;

      if (response.isSuccess) {
        EasyLoading.showSuccess('Store information updated successfully!');
        AppLoggerHelper.info('Store information updated successfully');
        Get.find<ProfileController>().loadUserProfile();
        Get.back();
      } else {
        final errorMessage = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to update store information';
        EasyLoading.showError(errorMessage);
        AppLoggerHelper.error('Store update failed: ${response.errorMessage}');
      }
    } catch (e) {
      isLoading.value = false;
      EasyLoading.dismiss();
      AppLoggerHelper.error('Error updating store information: $e');
      EasyLoading.showError('Failed to update store information. Please try again.');
    }
  }

  /// Change store photo - show bottom sheet for image selection
  void changeStorePhoto() {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 20),
            Text(
              'Select Image',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImagePickerOption(
                  icon: Icons.camera_alt,
                  label: 'Camera',
                  onTap: () => _pickImage(ImageSource.camera),
                ),
                _buildImagePickerOption(
                  icon: Icons.photo_library,
                  label: 'Gallery',
                  onTap: () => _pickImage(ImageSource.gallery),
                ),
              ],
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /// Build image picker option widget
  Widget _buildImagePickerOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(30),
            ),
            child: Icon(icon, size: 30, color: Colors.grey[600]),
          ),
          SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  /// Pick image from camera or gallery
  Future<void> _pickImage(ImageSource source) async {
    try {
      Get.back(); // Close bottom sheet
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        selectedImageFile.value = File(image.path);
        AppLoggerHelper.debug('Store image selected: ${image.path}');
      }
    } catch (e) {
      AppLoggerHelper.error('Error picking image: $e');
      EasyLoading.showError('Failed to pick image');
    }
  }

  /// validate store name field
  String? validateStoreName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Store name is required';
    }
    if (value.trim().length < 2) {
      return 'Store name must be at least 2 characters';
    }
    return null;
  }

  /// validate store description field
  String? validateStoreDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Store description is required';
    }
    if (value.trim().length < 10) {
      return 'Store description must be at least 10 characters';
    }
    return null;
  }

  /// validate store website field (optional)
  String? validateStoreWebsite(String? value) {
    if (value != null && value.trim().isNotEmpty) {
      // basic URL validation
      if (!value.trim().startsWith('http://') &&
          !value.trim().startsWith('https://')) {
        return 'Please enter a valid URL (must start with http:// or https://)';
      }
    }
    return null; // optional field, so no error if empty
  }

  /// validate store address field (optional)
  String? validateStoreAddress(String? value) {
    // Optional field, no validation needed
    return null;
  }

  @override
  void onClose() {
    storeNameController.dispose();
    storeDescriptionController.dispose();
    super.onClose();
  }
}
