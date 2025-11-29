import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/core/utils/validators/app_validator.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';

class RequestRefundController extends GetxController {
  static RequestRefundController get instance => Get.find();

  // Form key for validation
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Order information (passed from screen)
  String? orderId;
  String? productId;
  String? productName;
  String? productImage;
  double? productPrice;
  int? productQuantity;

  // Network caller instance
  final NetworkCaller _networkCaller = NetworkCaller();

  // Text editing controllers
  final TextEditingController reasonController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  // Selected dropdown reason
  final RxString selectedReason = ''.obs;

  // Preferred resolution options
  final RxString preferredResolution = ''.obs;
  // Use backend-accepted values: 'Refund Amount' or 'Replacement'
  final List<String> resolutionOptions = ['Refund Amount', 'Replacement'];

  // Image picker functionality
  final ImagePicker _picker = ImagePicker();
  final RxList<File> selectedImages = <File>[].obs;
  final RxBool isImagePickerLoading = false.obs;

  // Loading state
  final RxBool isLoading = false.obs;

  // Dropdown options for refund reasons
  final List<String> refundReasons = [
    'Product not as described',
    'Defective/Damaged product',
    'Wrong item received',
    'Size/Color mismatch',
    'Product quality issues',
    'Changed my mind',
    'Other',
  ];

  @override
  void onInit() {
    super.onInit();
    // Initialize with empty values
    selectedReason.value = '';
    preferredResolution.value = '';
  }

  /// Initialize order data from screen arguments
  void initializeOrderData({
    required String orderIdValue,
    String? productIdValue,
    String? productNameValue,
    String? productImageValue,
    double? productPriceValue,
    int? productQuantityValue,
  }) {
    orderId = orderIdValue;
    productId = productIdValue;
    productName = productNameValue;
    productImage = productImageValue;
    productPrice = productPriceValue;
    productQuantity = productQuantityValue;

    AppLoggerHelper.info(
      'Order data initialized: orderId=$orderId, productId=$productId',
    );
  }

  @override
  void onClose() {
    reasonController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  /// Validate reason selection
  String? validateReason(String? value) {
    if (selectedReason.value.isEmpty) {
      return 'Please select a reason for refund';
    }
    return null;
  }

  /// Validate description field
  String? validateDescription(String? value) {
    return AppValidator.validateDescription(
      value,
      minLength: 10,
      fieldName: 'Issue description',
    );
  }

  /// Validate preferred resolution
  String? validatePreferredResolution() {
    if (preferredResolution.value.isEmpty) {
      return 'Please select your preferred resolution';
    }
    return null;
  }

  /// Set selected reason
  void setSelectedReason(String reason) {
    selectedReason.value = reason;
    reasonController.text = reason;
  }

  /// Set preferred resolution
  void setPreferredResolution(String resolution) {
    preferredResolution.value = resolution;
  }

  /// Show image picker bottom sheet
  void showImagePickerBottomSheet() {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E1DC),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),

              // Title
              const Text(
                'Choose Image Source',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0C4651),
                ),
              ),
              const SizedBox(height: 32),

              // Options
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Camera Option
                  InkWell(
                    onTap: () {
                      Get.back();
                      _pickImageFromCamera();
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 20,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: 60,
                            width: 60,
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF0C4651,
                              ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.camera_alt_outlined,
                              color: Color(0xFF0C4651),
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Camera',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF0C4651),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Gallery Option
                  InkWell(
                    onTap: () {
                      Get.back();
                      _pickImageFromGallery();
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 20,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: 60,
                            width: 60,
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF0C4651,
                              ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.photo_library_outlined,
                              color: Color(0xFF0C4651),
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Gallery',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF0C4651),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      ignoreSafeArea: false,
    );
  }

  /// Pick image from camera
  Future<void> _pickImageFromCamera() async {
    try {
      if (selectedImages.length >= 5) {
        EasyLoading.showError('Maximum 5 images allowed');
        return;
      }

      isImagePickerLoading.value = true;

      // Check camera permission
      PermissionStatus cameraPermission = await Permission.camera.status;
      if (cameraPermission.isDenied) {
        cameraPermission = await Permission.camera.request();
      }

      if (cameraPermission.isPermanentlyDenied) {
        EasyLoading.showError('Camera permission is required');
        return;
      }

      if (!cameraPermission.isGranted) {
        EasyLoading.showError('Camera permission denied');
        return;
      }

      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        selectedImages.add(File(image.path));
        EasyLoading.showSuccess('Photo captured successfully');
        AppLoggerHelper.info('Image captured from camera: ${image.path}');
      }
    } catch (error) {
      AppLoggerHelper.error('Camera image capture error', error);
      EasyLoading.showError('Failed to capture photo');
    } finally {
      isImagePickerLoading.value = false;
    }
  }

  /// Pick image from gallery
  Future<void> _pickImageFromGallery() async {
    try {
      if (selectedImages.length >= 5) {
        EasyLoading.showError('Maximum 5 images allowed');
        return;
      }

      isImagePickerLoading.value = true;

      // Check gallery permission
      // On Android the system picker is used and explicit storage permission
      // is often not required. Try a direct pick first and fall back to
      // requesting storage permission only if the pick fails with a
      // permission-related error.

      XFile? image;
      if (!Platform.isIOS) {
        try {
          image = await _picker.pickImage(
            source: ImageSource.gallery,
            maxWidth: 1024,
            maxHeight: 1024,
            imageQuality: 85,
          );
        } catch (error) {
          AppLoggerHelper.warning(
            'Direct gallery pick failed, will request permission: $error',
          );
          // Fall through to permission request below
        }
      }

      if (Platform.isIOS || image == null) {
        // iOS requires photo permission. Also if direct pick on Android
        // returned null due to permission issues, request storage permission
        // as a fallback.
        PermissionStatus permission;
        if (Platform.isIOS) {
          permission = await Permission.photos.status;
          if (permission.isDenied) {
            permission = await Permission.photos.request();
          }
        } else {
          permission = await Permission.storage.status;
          if (permission.isDenied) {
            permission = await Permission.storage.request();
          }
        }

        if (permission.isPermanentlyDenied) {
          EasyLoading.showError(
            'Gallery permission is required. Please enable it in app settings.',
          );
          AppLoggerHelper.error('Gallery permission permanently denied');
          // Optionally open app settings to let user grant permission
          openAppSettings();
          return;
        }

        if (!permission.isGranted) {
          EasyLoading.showError('Gallery permission denied');
          AppLoggerHelper.warning('Gallery permission denied by user');
          return;
        }

        // After permission granted, try picking image
        image = await _picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 85,
        );
      }

      if (image != null) {
        selectedImages.add(File(image.path));
        // EasyLoading.showSuccess('Image selected successfully');
        AppLoggerHelper.info('Image selected from gallery: ${image.path}');
      }
    } catch (error) {
      AppLoggerHelper.error('Gallery image selection error', error);
      EasyLoading.showError('Failed to select image');
    } finally {
      isImagePickerLoading.value = false;
    }
  }

  /// Remove image from selected images
  void removeImage(int index) {
    if (index >= 0 && index < selectedImages.length) {
      selectedImages.removeAt(index);
      AppLoggerHelper.info('Image removed at index: $index');
    }
  }

  /// Validate entire form
  bool validateForm() {
    final isFormValid = formKey.currentState?.validate() ?? false;
    final isReasonValid = validateReason(null) == null;
    final isResolutionValid = validatePreferredResolution() == null;

    if (!isReasonValid) {
      EasyLoading.showError('Please select a reason for refund');
      return false;
    }

    if (!isResolutionValid) {
      EasyLoading.showError('Please select your preferred resolution');
      return false;
    }

    return isFormValid;
  }

  /// Submit refund request to API
  Future<void> requestRefund() async {
    if (!validateForm()) {
      return;
    }

    // Validate required order data
    if (orderId == null || orderId!.isEmpty) {
      EasyLoading.showError('Order ID is required');
      AppLoggerHelper.error(
        'Order ID not found when submitting refund request',
      );
      return;
    }

    bool dialogShown = false;
    try {
      isLoading.value = true;

      // Get user authentication token
      final token = StorageService.token;
      if (token == null || token.isEmpty) {
        EasyLoading.showError('Authentication required. Please login again.');
        AppLoggerHelper.error('User token not found for refund request');
        return;
      }

      // Show dialog-style loading overlay while submitting
      Get.dialog(
        Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(24.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LoadingAnimationWidget.stretchedDots(
                  color: AppColors.primaryColor,
                  size: 50.r,
                ),
                SizedBox(height: 16.h),
                Text(
                  'Submitting request...',
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF333333),
                  ),
                ),
              ],
            ),
          ),
        ),
        barrierDismissible: false,
      );
      dialogShown = true;

      // Prepare multipart form fields
      final Map<String, dynamic> fields = {
        'orderId': orderId!,
        'refundReason': selectedReason.value,
        'describeIssue': descriptionController.text.trim(),
        'preferredResolution': preferredResolution.value,
      };

      // Add optional product information if available
      if (productId != null && productId!.isNotEmpty) {
        fields['productId'] = productId!;
      }

      // Prepare image files for multipart request
      List<http.MultipartFile> imageFiles = [];
      for (int i = 0; i < selectedImages.length; i++) {
        final file = selectedImages[i];
        final multipartFile = await http.MultipartFile.fromPath(
          'images', // Field name as shown in the API screenshot
          file.path,
          filename:
              'refund_image_${i + 1}_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
        imageFiles.add(multipartFile);
      }

      AppLoggerHelper.info(
        'Submitting refund request with ${imageFiles.length} images',
      );
      AppLoggerHelper.debug('Request fields: $fields');

      // Make API call using NetworkCaller multipartRequest
      final response = await _networkCaller.multipartRequest(
        ApiConstant.requestRefundUrl,
        method: 'POST',
        fields: fields,
        files: imageFiles,
        token: token,
      );

      if (response.isSuccess) {
        // Success handling
        AppLoggerHelper.info('Refund request submitted successfully');
        if (dialogShown) {
          Get.back(); // close dialog
          dialogShown = false;
        }
        // Clear form after successful submission
        _clearForm();
        EasyLoading.showSuccess('Refund request submitted successfully!');
        // Navigate back to previous screen
        Get.back();
      } else {
        // Handle API error response
        if (dialogShown) {
          Get.back(); // close dialog
          dialogShown = false;
        }
        final errorMessage = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to submit refund request';

        AppLoggerHelper.error(
          'Refund request failed: ${response.statusCode} - $errorMessage',
        );
        EasyLoading.showError(errorMessage);
      }
    } catch (error) {
      AppLoggerHelper.error('Refund request submission error', error);
      if (dialogShown) {
        try {
          Get.back();
        } catch (_) {}
        dialogShown = false;
      }
      EasyLoading.showError(
        'Failed to submit refund request. Please try again.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Submit refund request (wrapper method for backward compatibility)
  Future<void> submitRefundRequest() async {
    await requestRefund();
  }

  /// Clear form data
  void _clearForm() {
    reasonController.clear();
    descriptionController.clear();
    selectedReason.value = '';
    preferredResolution.value = '';
    selectedImages.clear();
  }

  /// Navigate back
  void navigateBack() {
    Get.back();
  }
}
