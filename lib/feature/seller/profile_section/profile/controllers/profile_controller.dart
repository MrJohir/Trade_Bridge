import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/models/user_model.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/common/auth/controller/login_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/analytics/views/analytics_screen.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion/views/screens/promotion_page_screen.dart';
import 'package:hamdann71/routes/app_routes.dart';

class ProfileController extends GetxController {

  static ProfileController get instance => Get.find();
  // user information
  RxString userName = 'Darrell Steward'.obs;
  RxString userEmail = 'georgia.young@example.com'.obs;
  RxString userPhone = '+1 (555) 123-4567'.obs;
  RxString userAddress = '123 Main St, New York'.obs;
  RxString userAvatar = ''.obs;
  RxString businessLogo = ''.obs;
  RxString businessName = ''.obs;
  RxString businessDescription = ''.obs;
  RxString userPlan = ''.obs;
  RxBool isPaidPlan = false.obs;
  RxString checkoutSecretKey = ''.obs;
  RxString stripeAccountId = ''.obs;
  RxString userState = ''.obs;
  RxString userCity = ''.obs;
  RxString userZip = ''.obs;
  RxString userStreetAddress = ''.obs;

  // loading state
  RxBool isLoading = true.obs;

  // settings
  RxBool notificationsEnabled = false.obs;
  RxString selectedLanguage = 'English'.obs;

  // methods
  void navigateToStoreInformation() {
    // Navigate to store information screen with data
    Get.toNamed(
      AppRoute.storeInformation,
      arguments: {
        'storeName': businessName.value.isNotEmpty ? businessName.value : userName.value,
        'storeDescription': businessDescription.value,
        'storeImageUrl': businessLogo.value,
      },
    );
    debugPrint('Navigate to Store Information');
    debugPrint('Business Name: ${businessName.value}');
    debugPrint('Business Description: ${businessDescription.value}');
    debugPrint('Business Logo: ${businessLogo.value}');
  }

  void navigateToAnalyticsEarnings() {
    // navigate to analytics & earnings screen
    Get.to(() => AnalyticsScreen());
    debugPrint('Navigate to Analytics & Earnings');
  }

  void navigateToPromotions() {
    // navigate to promotions screen
    debugPrint('Navigate to Promotions');
    Get.to(() => PromotionPageScreen());
  }

  void navigateToPaymentMethod() {
    // navigate to payment method screen
    debugPrint('Navigate to Payment Method');
    Get.toNamed(AppRoute.getSellerPaymentMethodScreen());
  }

  void toggleNotifications(bool value) {
    notificationsEnabled.value = value;
    // save to local storage or api call
    debugPrint('Notifications toggled: $value');
  }

  void navigateToPassword() {
    // navigate to password change screen
    Get.toNamed(AppRoute.updatePassword);
    debugPrint('Navigate to Password');
  }

  void navigateToLanguage() {
    // navigate to language selection screen
    debugPrint('Navigate to Language');
  }

  void navigateToSubscriptionPlan() {
    // navigate to subscription plan screen
    Get.toNamed(AppRoute.subscriptionPlan);
    debugPrint('Navigate to Subscription Plan');
  }

  void navigateToContactSupport() {
    // navigate to contact & support screen
    Get.toNamed(AppRoute.getContactSupport());
    debugPrint('Navigate to Contact & Support');
  }

  void navigateToRateApp() {
    // Open app store/play store for rating
    _openAppForRating();
    debugPrint('Navigate to Rate App');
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

  // void logout() {
  //   // clear local storage
  //   StorageService.logoutUser();
  //   Get.offAllNamed(AppRoute.login);
  //   // show logout confirmation dialog
  //   // Get.dialog implementation would go here
  //   debugPrint('Logout');
  //   StorageService.logoutUser();
  //   Get.offAll(() => LoginScreen());
  // }

  Future<void> logout() async {
    isLoading.value = true;
    final ResponseData response = await NetworkCaller().postRequest(
      ApiConstant.sendLogoutUrl,
      body: {
        "userId": StorageService.userId ?? '',
        "deviceToken": LoginController.instance.deviceId,
      },
    );

    if (response.isSuccess &&
        response.responseData != null &&
        response.responseData['success'] == true) {
      isLoading.value = false;
      await StorageService.logoutUser();
      Get.offAllNamed(AppRoute.getLoginScreen());
      AppLoggerHelper.info('Logout successful on server side.');
    } else {
      isLoading.value = false;
      AppLoggerHelper.error(
        '❌ Logout API call failed: ${response.errorMessage}',
      );
    }
  }

  void editProfile() {
    debugPrint('ProfileController - editProfile called');
    debugPrint('ProfileController - Current values:');
    debugPrint('Name: ${userName.value}');
    debugPrint('Email: ${userEmail.value}');
    debugPrint('Phone: ${userPhone.value}');
    debugPrint('Address: ${userAddress.value}');
    debugPrint('Avatar: ${userAvatar.value}');
    debugPrint('CheckoutSecretKey: ${checkoutSecretKey.value}');
    debugPrint('StripeAccountId: ${stripeAccountId.value}');
    
    final addressData = _parseAddressData();
    debugPrint('ProfileController - Parsed address data: $addressData');
    
    // navigate to edit profile screen with user data
    final arguments = {
      'name': userName.value,
      'email': userEmail.value,
      'phone': userPhone.value,
      'address': userAddress.value,
      'avatar': userAvatar.value,
      'checkoutSecretKey': checkoutSecretKey.value,
      'stripeAccountId': stripeAccountId.value,
      // Pass individual address components if available
      'addressData': addressData,
    };
    
    debugPrint('ProfileController - Passing arguments: $arguments');
    
    Get.toNamed(
      AppRoute.profileEdit,
      arguments: arguments,
    );
    debugPrint('Navigate to Edit Profile');
  }

  /// Parse address data into components
  Map<String, dynamic> _parseAddressData() {
    // Try to parse the user address into components
    // Format: "123 Main St, New York, NY 10001"
    if (userStreetAddress.value.isNotEmpty ||
        userCity.value.isNotEmpty ||
        userState.value.isNotEmpty ||
        userZip.value.isNotEmpty) {
      return {
        'streetAddress': userStreetAddress.value,
        'city': userCity.value,
        'state': userState.value,
        'zip': userZip.value,
      };
    }

    final addressParts = userAddress.value.split(', ');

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

    return {
      'streetAddress': userAddress.value,
      'city': '',
      'state': '',
      'zip': '',
    };
  }

  @override
  void onInit() {
    super.onInit();
    loadUserProfile();
  }

  Future<void> loadUserProfile() async {
    isLoading.value = true;
    try {
      final token = StorageService.token;
      AppLoggerHelper.warning('Loading seller profile with token: $token');
      if (token == null) {
        AppLoggerHelper.error('No token found');
        isLoading.value = false;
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
        userPhone.value = user.businessInfo?.phoneNumber ?? userPhone.value;
        
        // Handle business info
        if (user.businessInfo != null && user.businessLogo.isNotEmpty) {
          businessLogo.value = user.businessLogo;
          businessName.value = user.businessInfo!.businessName;
          businessDescription.value = user.businessInfo!.businessDescription;
          debugPrint('ProfileController - Business info loaded:');
          debugPrint('Business Name: ${businessName.value}');
          debugPrint('Business Description: ${businessDescription.value}');
        } else {
          businessLogo.value = '';
          businessName.value = '';
          businessDescription.value = '';
          debugPrint('ProfileController - No business info in user data');
        }
        
        // Handle address properly
        if (user.address != null) {
          final fullAddress = '${user.address!.streetAddress}, ${user.address!.city}, ${user.address!.state} ${user.address!.zip}';
          userAddress.value = fullAddress;
          debugPrint('ProfileController - Updated address: $fullAddress');
          userState.value = user.address!.state;
          userCity.value = user.address!.city;
          userZip.value = user.address!.zip;
          userStreetAddress.value = user.address!.streetAddress;
        } else {
          userAddress.value = userAddress.value; // Keep existing value
          debugPrint('ProfileController - No address in user data');
          userState.value = '';
          userCity.value = '';
          userZip.value = '';
          userStreetAddress.value = '';
        }
        
        userAvatar.value = user.profileImage;
        checkoutSecretKey.value = user.checkoutSecretKey;
        stripeAccountId.value = user.stripeAccountId;
        isPaidPlan.value = user.isPaidPlan;
        userPlan.value = _formatPlan(user);
        
        debugPrint('ProfileController - Stripe fields loaded:');
        debugPrint('checkoutSecretKey: "${checkoutSecretKey.value}"');
        debugPrint('stripeAccountId: "${stripeAccountId.value}"');
        
        await StorageService.updatePlanStatus(
          isPaidPlan: user.isPaidPlan,
          subscriptionPlan: user.subscriptionPlan,
        );

        // Debug current profile data
        debugPrint('ProfileController - Profile loaded successfully:');
        debugPrint('Name: ${userName.value}');
        debugPrint('Email: ${userEmail.value}');
        debugPrint('Phone: ${userPhone.value}');
        debugPrint('Address: ${userAddress.value}');
        debugPrint('Avatar: ${userAvatar.value}');
      } else {
        debugPrint('Failed to load profile: ${response.errorMessage}');
        userState.value = '';
        userCity.value = '';
        userZip.value = '';
        userStreetAddress.value = '';
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String _formatPlan(UserModel user) {
    final plan = user.subscriptionPlan.trim();
    if (plan.isEmpty) {
      return user.isPaidPlan ? 'Paid Plan' : 'Free Plan';
    }

    return StorageService.formatPlanLabel(
      plan,
      isPaidPlanOverride: user.isPaidPlan,
    );
  }
}
