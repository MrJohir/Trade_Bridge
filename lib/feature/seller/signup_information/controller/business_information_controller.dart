import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/validator_helper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:country_picker/country_picker.dart';

class BusinessInformationController extends GetxController {
  static BusinessInformationController get instance =>
      Get.find<BusinessInformationController>();

  /// Text Controllers
  final TextEditingController businessNameController = TextEditingController();
  final TextEditingController businessDescriptionController =
      TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();

  /// Observable States
  final RxString selectedBusinessType = ''.obs;
  final RxString selectedCountry = 'United States'.obs;
  final RxString selectedCountryCode = '+1'.obs;
  final RxString selectedBusinessLogo = ''.obs;
  final RxBool isLoading = false.obs;
  final Rx<File?> selectedImageFile = Rx<File?>(null);
  final RxString selectedCountryFlag = '🇺🇸'.obs;

  /// Image Picker Instance
  final ImagePicker _picker = ImagePicker();

  /// Business Types
  final List<String> businessTypes = [
    'Retail Store',
    'Online Shop',
    'Restaurant',
    'Service Provider',
    'Manufacturer',
    'Wholesale Distributor',
    'Consulting Firm',
    'Technology Company',
    'Healthcare Provider',
    'Education Services',
  ];

  /// Show Business Type Bottom Sheet
  void showBusinessTypeBottomSheet() {
    Get.bottomSheet(
      Container(
        constraints: BoxConstraints(
          maxHeight: Get.height * 0.8, // Prevent overlap with system bar
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Bottom Sheet Handle
              Container(
                height: 4.h,
                width: 40.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E1DC),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),

              SizedBox(height: 20.h),

              /// Title
              Text(
                'Select Business Type',
                style: getTextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),

              SizedBox(height: 20.h),

              /// Business Types List
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: businessTypes.length,
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  itemBuilder: (context, index) {
                    final type = businessTypes[index];
                    final isSelected = selectedBusinessType.value == type;

                    return InkWell(
                      onTap: () {
                        selectedBusinessType.value = type;
                        Get.back();
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: 16.h,
                          horizontal: 16.w,
                        ),
                        margin: EdgeInsets.only(bottom: 8.h),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF0C4651).withValues(alpha: 0.1)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12.r),
                          border: isSelected
                              ? Border.all(
                                  color: const Color(0xFF0C4651),
                                  width: 1,
                                )
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              type,
                              style: getTextStyle(
                                fontSize: 16,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: isSelected
                                    ? const Color(0xFF0C4651)
                                    : AppColors.textColor,
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle,
                                color: Color(0xFF0C4651),
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      ignoreSafeArea: false,
    );
  }

  /// Show Country Picker
  void showCountrySelection() {
    showCountryPicker(
      context: Get.context!,
      showPhoneCode: true,
      onSelect: (Country country) {
        selectedCountry.value = country.name;
        selectedCountryCode.value = '+${country.phoneCode}';
        selectedCountryFlag.value = country.flagEmoji;
      },
      countryListTheme: CountryListThemeData(
        flagSize: 25,
        backgroundColor: Colors.white,
        textStyle: getTextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: AppColors.textColor,
        ),
        bottomSheetHeight: Get.height * 0.8,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
        inputDecoration: InputDecoration(
          labelText: 'Search',
          hintText: 'Start typing to search',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFFE2E1DC)),
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      ),
    );
  }

  /// Show Country Code Picker for Phone Number
  void showCountryCodeSelection() {
    showCountryPicker(
      context: Get.context!,
      showPhoneCode: true,
      onSelect: (Country country) {
        selectedCountryCode.value = '+${country.phoneCode}';
        selectedCountryFlag.value = country.flagEmoji;
      },
      countryListTheme: CountryListThemeData(
        flagSize: 25,
        backgroundColor: Colors.white,
        textStyle: getTextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: AppColors.textColor,
        ),
        bottomSheetHeight: Get.height * 0.8,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
        inputDecoration: InputDecoration(
          labelText: 'Search Country Code',
          hintText: 'Start typing to search',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFFE2E1DC)),
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      ),
    );
  }

  /// Pick Business Logo/Image with proper permissions
  Future<void> pickBusinessLogo() async {
    // Show option selection bottom sheet
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF8F7F2),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Bottom Sheet Handle
              Container(
                margin: EdgeInsets.only(bottom: 24.h),
                height: 4.h,
                width: 40.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E1DC),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),

              /// Title
              Text(
                'Choose Image Source',
                style: getTextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0C4651),
                ),
              ),

              SizedBox(height: 32.h),

              /// Options
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    /// Camera Option
                    InkWell(
                      onTap: () {
                        Get.back();
                        _pickImageFromCamera();
                      },
                      borderRadius: BorderRadius.circular(16.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: 16.h,
                          horizontal: 20.w,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              height: 60.h,
                              width: 60.w,
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF0C4651,
                                ).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: const Icon(
                                Icons.camera_alt_outlined,
                                color: Color(0xFF0C4651),
                                size: 28,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              'Camera',
                              style: getTextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF0C4651),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    /// Gallery Option
                    InkWell(
                      onTap: () {
                        Get.back();
                        _pickImageFromGallery();
                      },
                      borderRadius: BorderRadius.circular(16.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: 16.h,
                          horizontal: 20.w,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              height: 60.h,
                              width: 60.w,
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF0C4651,
                                ).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: const Icon(
                                Icons.photo_library_outlined,
                                color: Color(0xFF0C4651),
                                size: 28,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              'Gallery',
                              style: getTextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF0C4651),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      ignoreSafeArea: false,
    );
  }

  /// Pick image from camera with permission handling
  Future<void> _pickImageFromCamera() async {
    try {
      // Check camera permission
      PermissionStatus cameraPermission = await Permission.camera.status;

      if (cameraPermission.isDenied) {
        cameraPermission = await Permission.camera.request();
      }

      if (cameraPermission.isPermanentlyDenied) {
        Get.snackbar(
          'Permission Required',
          'Camera permission is permanently denied. Please enable it from settings.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFFE53340),
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
          mainButton: TextButton(
            onPressed: () => openAppSettings(),
            child: const Text(
              'Settings',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
        return;
      }

      if (!cameraPermission.isGranted) {
        Get.snackbar(
          'Permission Denied',
          'Camera permission is required to take photos',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFFE53340),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        return;
      }

      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        selectedImageFile.value = File(image.path);
        selectedBusinessLogo.value = image.name;

        Get.snackbar(
          'Success',
          'Photo captured successfully',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFF4CAF50),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to capture photo. Please try again.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFFE53340),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Pick image from gallery with permission handling
  Future<void> _pickImageFromGallery() async {
    try {
      // Check photo permission (iOS) and storage permission (Android)
      PermissionStatus permission;

      if (Platform.isIOS) {
        permission = await Permission.photos.status;
        if (permission.isDenied) {
          permission = await Permission.photos.request();
        }
      } else {
        // Android 13+ uses different permissions
        permission = await Permission.storage.status;
        if (permission.isDenied) {
          permission = await Permission.storage.request();
        }

        // For Android 13+, try media images permission
        if (!permission.isGranted) {
          permission = await Permission.manageExternalStorage.status;
          if (permission.isDenied) {
            permission = await Permission.manageExternalStorage.request();
          }
        }
      }

      // if (permission.isPermanentlyDenied) {
      //   Get.snackbar(
      //     'Permission Required',
      //     'Gallery access is permanently denied. Please enable it from settings.',
      //     snackPosition: SnackPosition.TOP,
      //     backgroundColor: const Color(0xFFE53340),
      //     colorText: Colors.white,
      //     duration: const Duration(seconds: 4),
      //     mainButton: TextButton(
      //       onPressed: () => openAppSettings(),
      //       child: const Text(
      //         'Settings',
      //         style: TextStyle(
      //           color: Colors.white,
      //           fontWeight: FontWeight.bold,
      //         ),
      //       ),
      //     ),
      //   );
      //   return;
      // }

      // if (!permission.isGranted) {
      //   Get.snackbar(
      //     'Permission Denied',
      //     'Gallery access is required to select photos',
      //     snackPosition: SnackPosition.TOP,
      //     backgroundColor: const Color(0xFFE53340),
      //     colorText: Colors.white,
      //     duration: const Duration(seconds: 3),
      //   );
      //   return;
      // }

      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        selectedImageFile.value = File(image.path);
        selectedBusinessLogo.value = image.name;

        Get.snackbar(
          'Success',
          'Image selected successfully',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFF4CAF50),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to select image. Please try again.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFFE53340),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Validate Business Information
  bool validateBusinessInfo() {
    // Validate business name
    final nameValidation = ValidatorHelper.validateName(
      businessNameController.text,
    );
    if (nameValidation != null) {
      Get.snackbar('Error', nameValidation.replaceAll('Name', 'Business name'));
      return false;
    }

    // Validate business type
    if (selectedBusinessType.value.isEmpty) {
      Get.snackbar('Error', 'Please select a business type');
      return false;
    }

    // Validate business description
    final descriptionValidation = ValidatorHelper.validateName(
      businessDescriptionController.text,
    );
    if (descriptionValidation != null) {
      Get.snackbar(
        'Error',
        descriptionValidation.replaceAll('Name', 'Business description'),
      );
      return false;
    }

    // Validate country
    if (selectedCountry.value.isEmpty) {
      Get.snackbar('Error', 'Please select a country');
      return false;
    }

    // Validate phone number
    final phoneValidation = ValidatorHelper.validatePhone(
      phoneNumberController.text,
    );
    if (phoneValidation != null) {
      Get.snackbar('Error', phoneValidation);
      return false;
    }

    return true;
  }

  /// Save Business Information
  Future<void> saveBusinessInformation() async {
    if (!validateBusinessInfo()) return;

    try {
      isLoading.value = true;

      /// Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      /// Here you would typically call your repository to save the data
      /// await BusinessRepository.instance.saveBusinessInformation({
      ///   'businessName': businessNameController.text.trim(),
      ///   'businessType': selectedBusinessType.value,
      ///   'description': businessDescriptionController.text.trim(),
      ///   'country': selectedCountry.value,
      ///   'phoneNumber': phoneNumberController.text.trim(),
      ///   'countryCode': selectedCountryCode.value,
      ///   'businessLogo': selectedBusinessLogo.value,
      /// });

      Get.snackbar(
        'Success',
        'Business information saved successfully!',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFFE6FF2A),
        colorText: const Color(0xFF0C4651),
        duration: const Duration(seconds: 3),
      );

      /// Navigate to next screen or back to previous screen
      Get.back();
    } catch (error) {
      Get.snackbar(
        'Error',
        'Failed to save business information. Please try again.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFFE53340),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // /// Skip Business Information
  // void skipBusinessInformation() {
  //   Get.dialog(
  //     AlertDialog(
  //       title: const Text('Skip Setup'),
  //       content: const Text(
  //         'Are you sure you want to skip business information? You can complete this later in settings.',
  //       ),
  //       actions: [
  //         TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
  //         TextButton(
  //           onPressed: () {
  //
  //           },
  //           child: const Text('Skip'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  /// Get Business Data for API
  Map<String, dynamic> getBusinessData() {
    return {
      'businessName': businessNameController.text.trim(),
      'businessType': selectedBusinessType.value,
      'description': businessDescriptionController.text.trim(),
      'country': selectedCountry.value,
      'phoneNumber': phoneNumberController.text.trim(),
      'countryCode': selectedCountryCode.value,
      'businessLogo': selectedBusinessLogo.value,
    };
  }

  @override
  void onClose() {
    /// Dispose controllers
    businessNameController.dispose();
    businessDescriptionController.dispose();
    phoneNumberController.dispose();
    super.onClose();
  }
}
