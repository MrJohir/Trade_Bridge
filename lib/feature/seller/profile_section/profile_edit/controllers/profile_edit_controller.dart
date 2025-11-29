import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/models/response_data_model.dart';

import 'package:hamdann71/feature/seller/profile_section/profile/controllers/profile_controller.dart'
    as seller_profile;
import 'package:hamdann71/feature/buyer/profile_screen/controllers/buyer_profile_controller.dart'
    as buyer_profile;

class ProfileEditController extends GetxController {
  static ProfileEditController get instance => Get.find();
  // text editing controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController zipController = TextEditingController();
  final TextEditingController streetAddressController = TextEditingController();
  final TextEditingController checkoutSecretKeyController =
      TextEditingController();
  final TextEditingController checkoutProcessingChannelIdController =
      TextEditingController();
  final TextEditingController stripeAccountIdController = TextEditingController();

  // form key for validation
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // loading state
  var isLoading = false.obs;

  // user data
  var userName = ''.obs;
  var userEmail = ''.obs;
  var userPhone = ''.obs;
  var userAddress = ''.obs;
  var userAvatar = ''.obs;

  // image picker
  final ImagePicker _picker = ImagePicker();
  var selectedImageFile = Rxn<File>();

  bool get isSeller =>
      (StorageService.role ?? '').toLowerCase() == 'seller';

  @override
  void onInit() {
    super.onInit();
    debugPrint('ProfileEditController - onInit called');
    debugPrint('ProfileEditController - isSeller: $isSeller');
    debugPrint('ProfileEditController - StorageService.role: ${StorageService.role}');
    // initialize with current user data
    _initializeUserData();
  }

  @override
  void onReady() {
    super.onReady();
    debugPrint('ProfileEditController - onReady called');
    
    // Give UI time to build, then reinitialize
    Future.delayed(const Duration(milliseconds: 100), () {
      _reinitializeAfterBuild();
      // Force another update after a short delay
      Future.delayed(const Duration(milliseconds: 200), () {
        _forceTextFieldUpdate();
      });
    });
  }

  /// Force text field updates
  void _forceTextFieldUpdate() {
    debugPrint('ProfileEditController - Forcing text field update');
    
    // Force update by reassigning text values
    final currentValues = {
      'name': nameController.text,
      'email': emailController.text,
      'phone': phoneController.text,
      'address': addressController.text,
      'state': stateController.text,
      'city': cityController.text,
      'zip': zipController.text,
      'street': streetAddressController.text,
      'checkoutSecretKey': checkoutSecretKeyController.text,
      'checkoutProcessingChannelId':
          checkoutProcessingChannelIdController.text,
      'stripeAccountId': stripeAccountIdController.text,
    };
    
    // Clear and reassign to trigger updates
    nameController.clear();
    emailController.clear();
    phoneController.clear();
    addressController.clear();
    stateController.clear();
    cityController.clear();
    zipController.clear();
    streetAddressController.clear();
    checkoutSecretKeyController.clear();
    checkoutProcessingChannelIdController.clear();
  stripeAccountIdController.clear();
    
    // Small delay then reassign
    Future.delayed(const Duration(milliseconds: 50), () {
      nameController.text = currentValues['name']!;
      emailController.text = currentValues['email']!;
      phoneController.text = currentValues['phone']!;
      addressController.text = currentValues['address']!;
      stateController.text = currentValues['state']!;
      cityController.text = currentValues['city']!;
      zipController.text = currentValues['zip']!;
      streetAddressController.text = currentValues['street']!;
      checkoutSecretKeyController.text =
          currentValues['checkoutSecretKey']!;
      checkoutProcessingChannelIdController.text =
          currentValues['checkoutProcessingChannelId']!;
    stripeAccountIdController.text = currentValues['stripeAccountId']!;
      
      update();
      debugPrint('ProfileEditController - Text field update completed');
    });
  }

  /// Re-initialize data after widget is fully built
  void _reinitializeAfterBuild() {
    final arguments = Get.arguments as Map<String, dynamic>?;
    debugPrint('ProfileEditController - Reinitializing after build...');
    
    if (arguments != null) {
      // Force update text controllers with the received data
      final name = arguments['name']?.toString() ?? '';
      final email = arguments['email']?.toString() ?? '';
      final phone = arguments['phone']?.toString() ?? '';
      final address = arguments['address']?.toString() ?? '';
      
      nameController.text = name;
      emailController.text = email;
      phoneController.text = phone;
      addressController.text = address;

      checkoutSecretKeyController.text =
          arguments['checkoutSecretKey']?.toString() ?? '';
      checkoutProcessingChannelIdController.text =
          arguments['checkoutProcessingChannelId']?.toString() ?? '';
    stripeAccountIdController.text = arguments['stripeAccountId']?.toString() ?? '';
      
      debugPrint('ProfileEditController - Reinitialize Stripe fields:');
      debugPrint('checkoutSecretKey: "${checkoutSecretKeyController.text}"');
      debugPrint('stripeAccountId: "${stripeAccountIdController.text}"');
      
      // Re-initialize address fields
      final addressData = arguments['addressData'] as Map<String, dynamic>?;
      if (addressData != null) {
        final state = addressData['state']?.toString() ?? '';
        final city = addressData['city']?.toString() ?? '';
        final zip = addressData['zip']?.toString() ?? '';
        final street = addressData['streetAddress']?.toString() ?? '';
        
        stateController.text = state;
        cityController.text = city;
        zipController.text = zip;
        streetAddressController.text = street;
      }
      
      debugPrint('ProfileEditController - Data reinitalized successfully');
      debugPrint('Name: "${nameController.text}"');
      debugPrint('Email: "${emailController.text}"');
      debugPrint('State: "${stateController.text}"');
      debugPrint('City: "${cityController.text}"');
      
      // Force UI update
      update();
    }
  }

  /// initialize user data from storage or API
  void _initializeUserData() {
    // Get data from arguments passed from profile screen
    final arguments = Get.arguments as Map<String, dynamic>?;

    debugPrint('ProfileEditController - Received arguments: $arguments');

    if (arguments != null) {
      userName.value = arguments['name'] ?? '';
      userEmail.value = arguments['email'] ?? '';
      userPhone.value = arguments['phone'] ?? '';
      userAddress.value = arguments['address'] ?? '';
      userAvatar.value = arguments['avatar'] ?? '';

      debugPrint('ProfileEditController - Parsed data:');
      debugPrint('Name: ${userName.value}');
      debugPrint('Email: ${userEmail.value}');
      debugPrint('Phone: ${userPhone.value}');
      debugPrint('Address: ${userAddress.value}');
      debugPrint('Avatar: ${userAvatar.value}');

      // Set text controllers with the received data
      nameController.text = userName.value;
      emailController.text = userEmail.value;
      phoneController.text = userPhone.value;
      addressController.text = userAddress.value;
      checkoutSecretKeyController.text =
          arguments['checkoutSecretKey']?.toString() ?? '';
      checkoutProcessingChannelIdController.text =
          arguments['checkoutProcessingChannelId']?.toString() ?? '';
      stripeAccountIdController.text =
          arguments['stripeAccountId']?.toString() ?? '';

      debugPrint('ProfileEditController - Text controllers set:');
      debugPrint('Name controller: "${nameController.text}"');
      debugPrint('Email controller: "${emailController.text}"');
      debugPrint('Phone controller: "${phoneController.text}"');
      debugPrint('Address controller: "${addressController.text}"');
      debugPrint('CheckoutSecretKey controller: "${checkoutSecretKeyController.text}"');
      debugPrint('StripeAccountId controller: "${stripeAccountIdController.text}"');
      debugPrint('StripeAccountId from arguments: "${arguments['stripeAccountId']}"');

      // Initialize address fields if available
      _initializeAddressFields(arguments);
      
      // If address fields are empty, set some default placeholders
      if (streetAddressController.text.isEmpty && 
          cityController.text.isEmpty && 
          stateController.text.isEmpty && 
          zipController.text.isEmpty) {
        debugPrint('ProfileEditController - Address fields are empty, setting placeholders');
        streetAddressController.text = '';
        cityController.text = '';
        stateController.text = '';
        zipController.text = '';
      }
    } else {
      debugPrint('ProfileEditController - No arguments received, using fallback data');
      // Fallback to sample data if no arguments
      nameController.text = 'Darrell Steward';
      emailController.text = 'georgia.young@example.com';
      phoneController.text = '+1 (555) 123-4567';
      addressController.text = '123 Main St, New York';
      stateController.text = 'New York';
      cityController.text = 'New York City';
      zipController.text = '10001';
      streetAddressController.text = '123 Main Street';
      checkoutSecretKeyController.text = '';
      checkoutProcessingChannelIdController.text = '';
      stripeAccountIdController.text = '';
    }

    // Add a delay to ensure UI is ready and force update
    Future.delayed(const Duration(milliseconds: 100), () {
      update();
      debugPrint('ProfileEditController - UI update triggered');
    });
  }

  /// Initialize address fields from user data
  void _initializeAddressFields(Map<String, dynamic> arguments) {
    try {
      // Initialize address fields if available in arguments
      final addressData = arguments['addressData'] as Map<String, dynamic>?;
      debugPrint('ProfileEditController - Address data from arguments: $addressData');
      
      if (addressData != null) {
        // Set state
        final state = addressData['state']?.toString() ?? '';
        stateController.text = state;
        debugPrint('ProfileEditController - Set state: "$state"');

        // Set city
        final city = addressData['city']?.toString() ?? '';
        cityController.text = city;
        debugPrint('ProfileEditController - Set city: "$city"');

        // Set zip code
        final zip = addressData['zip']?.toString() ?? '';
        zipController.text = zip;
        debugPrint('ProfileEditController - Set zip: "$zip"');

        // Set street address
        final streetAddress = addressData['streetAddress']?.toString() ?? '';
        streetAddressController.text = streetAddress;
        debugPrint('ProfileEditController - Set street address: "$streetAddress"');
      } else {
        debugPrint('ProfileEditController - No addressData in arguments, fields will be empty');
        // Set empty values explicitly
        stateController.text = '';
        cityController.text = '';
        zipController.text = '';
        streetAddressController.text = '';
      }

      debugPrint('ProfileEditController - Final field values:');
      debugPrint('State: "${stateController.text}"');
      debugPrint('City: "${cityController.text}"');
      debugPrint('ZIP: "${zipController.text}"');
      debugPrint('Street: "${streetAddressController.text}"');
    } catch (e) {
      debugPrint('Error initializing address fields: $e');
    }
  }

  /// validate and save user profile changes
  Future<void> saveChanges() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    isLoading.value = true;
    // EasyLoading.show(status: 'Updating profile...');
    debugPrint('Saving profile changes...');

    try {
      // Get user ID and token from storage
      final userId = StorageService.userId;
      final token = StorageService.token;

      if (userId == null || token == null) {
        debugPrint('User ID or token not found');
        EasyLoading.showError('User session expired. Please login again.');
        isLoading.value = false;
        return;
      }

      final state = stateController.text.trim();
      final city = cityController.text.trim();
      final zip = zipController.text.trim();
      final streetAddressInput = streetAddressController.text.trim();
      final fallbackAddress = addressController.text.trim();

      // Prepare profile data for API with correct structure
      final Map<String, dynamic> profileData = {
        'name': nameController.text.trim(),
        'state': state,
        'city': city,
        'zip': zip,
        'streetAddress':
            streetAddressInput.isNotEmpty ? streetAddressInput : fallbackAddress,
      };

      if (isSeller) {
        profileData['checkoutSecretKey'] =
            checkoutSecretKeyController.text.trim();
        profileData['checkoutProcessingChannelId'] =
            checkoutProcessingChannelIdController.text.trim();
        profileData['stripeAccountId'] = stripeAccountIdController.text.trim();
      }

      final refreshToken = StorageService.refreshToken;
      final headers = <String, String>{};
      if (refreshToken != null && refreshToken.isNotEmpty) {
        headers['Cookie'] = 'refreshToken=$refreshToken';
      }

      debugPrint('Profile data to save: $profileData');

      // Try different field names for image upload
      List<http.MultipartFile> files = [];
      if (selectedImageFile.value != null) {
        // Common field names to try: profileImage, avatar, image, photo, picture
        final imageFile = await http.MultipartFile.fromPath(
          'profileImage', // Start with this, we can change it based on server response
          selectedImageFile.value!.path,
        );
        files.add(imageFile);
      }

      // Make API call - use multipart only if there's an image
      final networkCaller = NetworkCaller();
      final url = ApiConstant.baseUrl + ApiConstant.updateProfile(userId);
      
      ResponseData response;
      if (files.isNotEmpty) {
        debugPrint('Making multipart request with ${files.length} files');
        debugPrint('File field name: avatar');
        // Try multipart request with image
        response = await networkCaller.multipartRequest(
          url,
          method: 'PUT',
          fields: profileData,
          files: files,
          token: 'Bearer $token',
          headers: headers.isEmpty ? null : headers,
        );
      } else {
        debugPrint('Making regular PUT request without image');
        // Use regular PUT request without image
        response = await networkCaller.putRequest(
          url,
          body: profileData,
          token: token,
          headers: headers.isEmpty ? null : headers,
        );
      }

      if (response.isSuccess) {
        isLoading.value = false;
        // Update profile controllers
        _updateProfileControllers();

        EasyLoading.showSuccess('Profile updated successfully!');

        Get.back();
        // Update both profile controllers after successful save
        _refreshProfileControllers();

      } else {
        isLoading.value = false;
        debugPrint('API Error: ${response.errorMessage}');
        debugPrint('Response data: ${response.responseData}');
        
        String errorMessage = response.errorMessage;
        
        // Check if it's the unexpected field error
        if (errorMessage.contains('Unexpected field') && files.isNotEmpty) {
          errorMessage = 'Profile updated but image upload failed. Please try again later.';
          
          // Update profile controllers even if image failed
          _updateProfileControllers();
          
          EasyLoading.showError(errorMessage);
          return;
        }
        
        EasyLoading.showError(
          errorMessage.isNotEmpty
              ? errorMessage
              : 'Failed to update profile. Please try again.',
        );
      }
    } catch (e) {
      debugPrint('Error saving profile: $e');
      EasyLoading.showError(
        'Network error. Please check your connection and try again.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// change profile picture
  void changeProfilePicture() {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20),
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
        debugPrint('Image selected: ${image.path}');
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      EasyLoading.showError('Failed to pick image');
    }
  }

  /// Update profile controllers with new data
  void _updateProfileControllers() {
    // Create full address string from components
    final fullAddress = '${streetAddressController.text.trim()}, ${cityController.text.trim()}, ${stateController.text.trim()} ${zipController.text.trim()}';

    // Update the main profile controller if it exists
    try {
      // Try to find seller profile controller
      final sellerProfileController = Get.find<seller_profile.ProfileController>();
      sellerProfileController.userName.value = nameController.text.trim();
      sellerProfileController.userEmail.value = emailController.text.trim();
      sellerProfileController.userPhone.value = phoneController.text.trim();
      sellerProfileController.userAddress.value = fullAddress;
      sellerProfileController.checkoutSecretKey.value = checkoutSecretKeyController.text.trim();
      try {
        // Try to set stripeAccountId if the controller exposes it
        (sellerProfileController as dynamic).stripeAccountId.value =
            stripeAccountIdController.text.trim();
      } catch (_) {}
    } catch (e) {
      debugPrint('Seller profile controller not found: $e');
    }

    try {
      // Try to find buyer profile controller
      final buyerProfileController =
          Get.find<buyer_profile.BuyerProfileController>();
      buyerProfileController.userName.value = nameController.text.trim();
      buyerProfileController.userEmail.value = emailController.text.trim();
      buyerProfileController.userPhone.value = phoneController.text.trim();
      buyerProfileController.shippingAddress.value = fullAddress;
    } catch (e) {
      debugPrint('Buyer profile controller not found: $e');
    }
  }

  /// Refresh profile controllers after successful save
  void _refreshProfileControllers() {
    try {
      if ((StorageService.role ?? '').toLowerCase() == 'buyer') {
        final buyerController = Get.find<buyer_profile.BuyerProfileController>();
        buyerController.loadUserProfile();
      } else {
        final sellerController = Get.find<seller_profile.ProfileController>();
        sellerController.loadUserProfile();
      }
    } catch (e) {
      debugPrint('Error refreshing profile controllers: $e');
    }
  }

  /// validate name field
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  /// validate email field
  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email';
    }
    return null;
  }

  /// validate phone field
  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    if (value.trim().length < 10) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  /// validate address field
  String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Address is required';
    }
    if (value.trim().length < 5) {
      return 'Please enter a complete address';
    }
    return null;
  }

  /// validate state field
  String? validateState(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'State is required';
    }
    if (value.trim().length < 2) {
      return 'Please enter a valid state';
    }
    return null;
  }

  /// validate city field
  String? validateCity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'City is required';
    }
    if (value.trim().length < 2) {
      return 'Please enter a valid city';
    }
    return null;
  }

  /// validate zip field
  String? validateZip(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'ZIP code is required';
    }
    if (value.trim().length < 3) {
      return 'Please enter a valid ZIP code';
    }
    return null;
  }

  String? validateCheckoutSecretKey(String? value) {
    if (!isSeller) return null;
    if (value == null || value.trim().isEmpty) {
      return 'Checkout secret key is required';
    }
    return null;
  }

  String? validateCheckoutProcessingChannelId(String? value) {
    if (!isSeller) return null;
    if (value == null || value.trim().isEmpty) {
      return 'Processing channel ID is required';
    }
    return null;
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    stateController.dispose();
    cityController.dispose();
    zipController.dispose();
    streetAddressController.dispose();
    checkoutSecretKeyController.dispose();
    checkoutProcessingChannelIdController.dispose();
    stripeAccountIdController.dispose();
    super.onClose();
  }
}
