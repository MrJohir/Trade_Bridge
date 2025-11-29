import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/models/user_model.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/buyer/profile_screen/views/screens/wishlist_screen.dart';
import 'package:hamdann71/routes/app_routes.dart';

class BuyerProfileController extends GetxController {
  static BuyerProfileController get instance => Get.find();

  // User data
  final RxString userName = 'Darrell Steward'.obs;
  final RxString userEmail = 'georgia.young@example.com'.obs;
  final RxString userPhone = '+1 (555) 123-4567'.obs;
  final RxString shippingAddress = '123 Main St, New York'.obs;
  final RxString userAvatar = ''.obs;

  // Settings
  final RxBool notificationsEnabled = true.obs;
  final RxString selectedLanguage = 'English'.obs;

  // Loading states
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserProfile();
  }

  Future<void> loadUserProfile() async {
    try {
      isLoading.value = true;
      final token = StorageService.token;
      AppLoggerHelper.warning('Loading seller profile with token: $token');
      if (token == null) {
        debugPrint('No token found');
        return;
      }
  
      final networkCaller = NetworkCaller();
      final url = ApiConstant.baseUrl + ApiConstant.myProfile;
      final response = await networkCaller.getRequest(
        url,
        token: 'Bearer $token',
      );

      if (response.isSuccess &&
          response.responseData is Map &&
          response.responseData['data'] != null) {
        final userJson = response.responseData['data'] as Map<String, dynamic>;
        final user = UserModel.fromJson(userJson);

        userName.value = user.name;
        userEmail.value = user.email;
        if (user.businessInfo != null &&
            user.businessInfo!.phoneNumber.isNotEmpty) {
          userPhone.value = user.businessInfo!.phoneNumber;
        }
        if (user.address != null) {
          shippingAddress.value =
              '${user.address!.streetAddress}, ${user.address!.city}, ${user.address!.state} ${user.address!.zip}';
        }
        // If business logo exists use it as avatar, otherwise empty.
        userAvatar.value = user.profileImage;
        await StorageService.updatePlanStatus(
          isPaidPlan: user.isPaidPlan,
          subscriptionPlan: user.subscriptionPlan,
        );
      } else {
        debugPrint('Failed to load profile: ${response.errorMessage}');
      }
    } catch (error) {
      debugPrint('Error loading profile: $error');
    } finally {
      isLoading.value = false;
    }
  }

  void onEditProfile() {
    // Navigate to edit profile screen with user data
    Get.toNamed(
      AppRoute.profileEdit,
      arguments: {
        'name': userName.value,
        'email': userEmail.value,
        'phone': userPhone.value,
        'address': shippingAddress.value,
        'avatar': userAvatar.value,
        // Pass individual address components if available
        'addressData': _parseAddressData(),
      },
    );
  }

  /// Parse address data into components
  Map<String, dynamic> _parseAddressData() {
    // Try to parse the shipping address into components
    // Format: "123 Main St, New York, NY 10001"
    final addressParts = shippingAddress.value.split(', ');
    
    if (addressParts.length >= 3) {
      final streetAddress = addressParts[0];
      final city = addressParts[1];
      final stateAndZip = addressParts[2].split(' ');
      final state = stateAndZip.isNotEmpty ? stateAndZip[0] : '';
      final zip = stateAndZip.length > 1 ? stateAndZip.sublist(1).join(' ') : '';
      
      return {
        'streetAddress': streetAddress,
        'city': city,
        'state': state,
        'zip': zip,
      };
    }
    
    // If parsing fails, return empty data
    return {
      'streetAddress': shippingAddress.value,
      'city': '',
      'state': '',
      'zip': '',
    };
  }

  void onWishlistTap() {
    Get.to(() => const WishlistScreen());
  }

  void onPaymentMethodTap() {}

  void toggleNotifications(bool value) {
    notificationsEnabled.value = value;
  }

  void onPasswordTap() {
    Get.toNamed(AppRoute.updatePassword);
  }

  void onLanguageTap() {}

  void onContactSupportTap() {
    // Navigate to contact support screen
    Get.toNamed(AppRoute.getContactSupport());
  }

  void onRateAppTap() {
    // Open app for rating
    _openAppForRating();
  }

  /// Open app for rating - shows dialog with instructions
  void _openAppForRating() {
    Get.dialog(
      AlertDialog(
        title: const Text('Rate Our App'),
        content: const Text(
          'We hope you\'re enjoying our app! Would you like to rate us on the app store? Your feedback helps us improve.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Later')),
          TextButton(
            onPressed: () {
              Get.back();
              _showRatingInstructions();
            },
            child: const Text('Rate Now'),
          ),
        ],
      ),
    );
  }

  /// Show rating instructions since we can't directly open app store
  void _showRatingInstructions() {
    Get.dialog(
      AlertDialog(
        title: const Text('Rate Hamdann71'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('To rate our app:'),
            SizedBox(height: 8),
            Text('📱 On Android:'),
            Text('• Open Google Play Store'),
            Text('• Search for "Hamdann71"'),
            Text('• Tap "Rate & Review"'),
            SizedBox(height: 12),
            Text('🍎 On iOS:'),
            Text('• Open App Store'),
            Text('• Search for "Hamdann71"'),
            Text('• Scroll down and tap "Write a Review"'),
            SizedBox(height: 12),
            Text('Thank you for your support! 🙏'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Got it!')),
        ],
      ),
    );
  }


    // Clear token & userId from SharedPreferences

    void logout() async{

      Get.offAllNamed(AppRoute.getLoginScreen());
      await StorageService.logoutUser();
    
    }
}
