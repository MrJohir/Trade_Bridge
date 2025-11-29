import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/validator_helper.dart';

class AddressPaymentController extends GetxController {
  static AddressPaymentController get instance =>
      Get.find<AddressPaymentController>();

  /// Text Controllers
  final TextEditingController streetAddressController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController expiryDateController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();
  final TextEditingController billingAddressController =
      TextEditingController();
  final TextEditingController zipController = TextEditingController();
  final TextEditingController checkoutSecretKeyController =
      TextEditingController();
  final TextEditingController checkoutProcessingChannelIdController =
      TextEditingController();
  final TextEditingController stripePaymentIdController =
      TextEditingController();
  final TextEditingController stripeAccountIdController =
      TextEditingController();

  /// Observable States
  final RxString selectedState = ''.obs;
  final RxString selectedCity = ''.obs;
  final RxString selectedPaymentMethod = 'checkout'.obs;
  final RxBool isLoading = false.obs;

  /// States and Cities Data
  final List<String> states = [
    'California',
    'New York',
    'Texas',
    'Florida',
    'Illinois',
    'Washington',
    'Nevada',
    'Arizona',
  ];

  final Map<String, List<String>> cities = {
    'California': ['Los Angeles', 'San Francisco', 'San Diego', 'Sacramento'],
    'New York': ['New York City', 'Buffalo', 'Albany', 'Rochester'],
    'Texas': ['Houston', 'Dallas', 'Austin', 'San Antonio'],
    'Florida': ['Miami', 'Orlando', 'Tampa', 'Jacksonville'],
    'Illinois': ['Chicago', 'Springfield', 'Rockford', 'Peoria'],
    'Washington': ['Seattle', 'Spokane', 'Tacoma', 'Vancouver'],
    'Nevada': ['Las Vegas', 'Reno', 'Carson City', 'Henderson'],
    'Arizona': ['Phoenix', 'Tucson', 'Mesa', 'Scottsdale'],
  };

  /// Available Payment Methods
  final List<Map<String, String>> paymentMethods = [
    // {
    //   'title': 'Bank account',
    //   'value': 'Bank Transfer',
    //   'image': 'assets/images/bank-card.png',
    // },
    // {'title': 'Paypal', 'value': 'PayPal', 'image': 'assets/images/paypal.png'},
    {
      'title': 'Checkout',
      'value': 'Visa',
      'image': 'assets/images/checkout_logo.jpeg',
    },
  ];

  @override
  void onInit() {
    super.onInit();

    /// Initialize billing address auto-population
    stateController.addListener(_updateBillingAddress);
    cityController.addListener(_updateBillingAddress);
    streetAddressController.addListener(_updateBillingAddress);
  }

  /// Update State Selection
  void updateSelectedState(String? state) {
    if (state != null) {
      selectedState.value = state;
      selectedCity.value = ''; // Reset city when state changes
    }
  }

  /// Update City Selection
  void updateSelectedCity(String? city) {
    if (city != null) {
      selectedCity.value = city;
    }
  }

  /// Update Payment Method Selection
  void updatePaymentMethod(String method) {
    selectedPaymentMethod.value = method;
  }

  /// Show State Selection Bottom Sheet
  void showStateBottomSheet() {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// Bottom Sheet Handle
            Container(
              margin: EdgeInsets.only(top: 12.h),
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
              'Select State',
              style: getTextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textColor,
              ),
            ),

            SizedBox(height: 20.h),

            /// States List
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: states.length,
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                itemBuilder: (context, index) {
                  final state = states[index];
                  final isSelected = selectedState.value == state;

                  return InkWell(
                    onTap: () {
                      updateSelectedState(state);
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
                            ? AppColors.primaryColor.withValues(alpha: 0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            state,
                            style: getTextStyle(
                              fontSize: 16,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: isSelected
                                  ? AppColors.buttontext
                                  : AppColors.textColor,
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              color: AppColors.buttontext,
                              size: 20.sp,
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
      isScrollControlled: true,
    );
  }

  /// Show City Selection Bottom Sheet
  void showCityBottomSheet() {
    final availableCities = getCitiesForState();
    if (availableCities.isEmpty) {
      Get.snackbar('Error', 'Please select a state first');
      return;
    }

    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// Bottom Sheet Handle
            Container(
              margin: EdgeInsets.only(top: 12.h),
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
              'Select City',
              style: getTextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textColor,
              ),
            ),

            SizedBox(height: 20.h),

            /// Cities List
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: availableCities.length,
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                itemBuilder: (context, index) {
                  final city = availableCities[index];
                  final isSelected = selectedCity.value == city;

                  return InkWell(
                    onTap: () {
                      updateSelectedCity(city);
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
                            ? AppColors.primaryColor.withValues(alpha: 0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            city,
                            style: getTextStyle(
                              fontSize: 16,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: isSelected
                                  ? AppColors.buttontext
                                  : AppColors.textColor,
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              color: AppColors.buttontext,
                              size: 20.sp,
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
      isScrollControlled: true,
    );
  }

  /// Get Cities for Selected State
  List<String> getCitiesForState() {
    if (selectedState.value.isEmpty) return [];
    return cities[selectedState.value] ?? [];
  }

  /// Auto-populate Billing Address
  void _updateBillingAddress() {
    if (streetAddressController.text.isNotEmpty &&
        cityController.text.isNotEmpty &&
        stateController.text.isNotEmpty) {
      billingAddressController.text =
          '${streetAddressController.text}, ${cityController.text}, ${stateController.text}';
    }
  }

  /// Validate Address Information
  bool validateAddressInfo() {
    // Validate state
    final stateValidation = ValidatorHelper.validateName(stateController.text);
    if (stateValidation != null) {
      Get.snackbar('Error', stateValidation.replaceAll('Name', 'State'));
      return false;
    }

    // Validate city
    final cityValidation = ValidatorHelper.validateName(cityController.text);
    if (cityValidation != null) {
      Get.snackbar('Error', cityValidation.replaceAll('Name', 'City'));
      return false;
    }

    // Validate ZIP code using ValidatorHelper
    final zipValidation = ValidatorHelper.validateName(zipController.text);
    if (zipValidation != null) {
      Get.snackbar('Error', zipValidation.replaceAll('Name', 'ZIP code'));
      return false;
    }

    // Validate street address using ValidatorHelper
    final addressValidation = ValidatorHelper.validateName(
      streetAddressController.text,
    );
    if (addressValidation != null) {
      Get.snackbar(
        'Error',
        addressValidation.replaceAll('Name', 'Street address'),
      );
      return false;
    }

    return true;
  }

  /// Validate Payment Information (for Stripe)
  bool validatePaymentInfo() {
    if (selectedPaymentMethod.value == 'Stripe') {
      // Validate card number
      final cardValidation = ValidatorHelper.validateName(
        cardNumberController.text,
      );
      if (cardValidation != null) {
        Get.snackbar('Error', cardValidation.replaceAll('Name', 'Card number'));
        return false;
      }

      // Validate expiry date
      final expiryValidation = ValidatorHelper.validateName(
        expiryDateController.text,
      );
      if (expiryValidation != null) {
        Get.snackbar(
          'Error',
          expiryValidation.replaceAll('Name', 'Expiry date'),
        );
        return false;
      }

      // Validate CVV
      final cvvValidation = ValidatorHelper.validateName(cvvController.text);
      if (cvvValidation != null) {
        Get.snackbar('Error', cvvValidation.replaceAll('Name', 'CVV'));
        return false;
      }

      // Validate billing address
      final billingValidation = ValidatorHelper.validateName(
        billingAddressController.text,
      );
      if (billingValidation != null) {
        Get.snackbar(
          'Error',
          billingValidation.replaceAll('Name', 'Billing address'),
        );
        return false;
      }
    }

    return true;
  }

  /// Save Information
  Future<void> saveInformation() async {
    if (!validateAddressInfo()) return;
    if (!validatePaymentInfo()) return;

    try {
      isLoading.value = true;

      /// Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      /// Here you would typically call your repository to save the data
      /// await AddressPaymentRepository.instance.saveAddressAndPayment({
      ///   'address': getAddressData(),
      ///   'payment': getPaymentData(),
      /// });

      Get.snackbar(
        'Success',
        'Address and payment information saved successfully!',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFFE6FF2A),
        colorText: const Color(0xFF0C4651),
        duration: const Duration(seconds: 3),
      );

      /// Navigate to next screen or back
      Get.back();
    } catch (error) {
      Get.snackbar(
        'Error',
        'Failed to save information. Please try again.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFFE53340),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Skip Information
  void skipInformation() {
    Get.dialog(
      AlertDialog(
        title: const Text('Skip Setup'),
        content: const Text(
          'Are you sure you want to skip address and payment setup? You can complete this later in settings.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back(); // Close dialog
              // Navigate to Business Information Screen
              Get.toNamed('/business_information');
            },
            child: const Text('Skip'),
          ),
        ],
      ),
    );
  }

  /// Get Address Data for API
  Map<String, dynamic> getAddressData() {
    return {
      'state': stateController.text.trim(),
      'city': cityController.text.trim(),
      'zip': zipController.text.trim(),
      'streetAddress': streetAddressController.text.trim(),
    };
  }

  /// Get Payment Data for API
  Map<String, dynamic> getPaymentData() {
    final data = {
      'paymentMethod': selectedPaymentMethod.value,
      'stripePaymentId': stripePaymentIdController.text.trim(),
      'stripeAccountId': stripeAccountIdController.text.trim(),
    };

    if (selectedPaymentMethod.value == 'Stripe') {
      data.addAll({
        'cardNumber': cardNumberController.text.trim(),
        'expiryDate': expiryDateController.text.trim(),
        'cvv': cvvController.text.trim(),
        'billingAddress': billingAddressController.text.trim(),
      });
    }

    return data;
  }

  @override
  void onClose() {
    /// Dispose controllers
    streetAddressController.dispose();
    stateController.dispose();
    cityController.dispose();
    cardNumberController.dispose();
    expiryDateController.dispose();
    cvvController.dispose();
    billingAddressController.dispose();
    zipController.dispose();
    checkoutSecretKeyController.dispose();
    checkoutProcessingChannelIdController.dispose();
    stripePaymentIdController.dispose();
    stripeAccountIdController.dispose();
    super.onClose();
  }
}
