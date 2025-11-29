// ignore_for_file: library_prefixes

import 'package:get/get.dart';
import 'package:hamdann71/feature/buyer/notification/views/screen/notification_screen.dart';
import 'package:hamdann71/feature/buyer/payment/views/screens/buyer_payment_screen.dart';
import 'package:hamdann71/feature/buyer/payment/views/screens/payment_webview_screen.dart';
import 'package:hamdann71/feature/seller/profile_section/payment_method/views/screens/seller_payment_method_screen.dart';
import 'package:hamdann71/feature/buyer/order_confirm/views/views/screens/order_confrm_screen.dart';
import 'package:hamdann71/feature/common/auth/view/screen/login_screen.dart';
import 'package:hamdann71/feature/common/auth/view/screen/select_role_screen.dart';
import 'package:hamdann71/feature/common/auth/view/screen/lets_get_screen.dart';
import 'package:hamdann71/feature/common/auth/view/screen/signup_screen.dart';
import 'package:hamdann71/feature/common/auth/controller/lets_get_controller.dart';
import 'package:hamdann71/feature/buyer/bottom_nav_bar/views/screens/bottom_nav_bar_screen.dart';
import 'package:hamdann71/feature/common/onboarding/view/screen/onboarding_page.dart';
import 'package:hamdann71/feature/seller/bottom_navbar/view/screen/seller_bottom_navbar.dart';
import 'package:hamdann71/feature/seller/signup_information/view/screen/adress_and_payment_informmation.dart';
import 'package:hamdann71/feature/seller/signup_information/view/screen/business_information_screen.dart';
import 'package:hamdann71/feature/seller/pricing_plan/choose_plan/views/screens/choose_plan_screen.dart';
import 'package:hamdann71/feature/seller/profile_section/profile_edit/views/screens/profile_edit_screen.dart';
import 'package:hamdann71/feature/seller/profile_section/store_information/views/screens/store_information_screen.dart';
import 'package:hamdann71/feature/seller/profile_section/update_password/views/screens/update_password_screen.dart';
import 'package:hamdann71/feature/seller/profile_section/contact_support/views/screens/contact_support_screen.dart';
import 'package:hamdann71/feature/seller/profile_section/subscription_plan/views/screens/subscription_plan_screen.dart';



import 'package:hamdann71/feature/buyer/order/views/screens/order_details_screen.dart'
    as BuyerOrderDetails;
import 'package:hamdann71/feature/common/auth/view/screen/forget_password_screen.dart';
import 'package:hamdann71/feature/common/auth/view/screen/verify_otp_screen.dart';
import 'package:hamdann71/feature/common/auth/view/screen/set_new_password_screen.dart';

class AppRoute {
  AppRoute._();

  static const String login = '/login';
  static const String onboarding = '/onboarding';
  static const String letsGetStart = '/lets-get-start';
  static const String signup = '/signup';
  static const String role = '/role';

  static const String sellerHome = '/seller-home';
  static const String bottomNavBarScreen = '/bottomNavBarScreen';
  static const String notificationScreen = '/notificationScreen';
  static const String payment = '/payment';
  static const String paymentWebview = '/payment-webview';
  static const String checkoutPayment = '/checkout-payment';
  static const String sellerPaymentMethod = '/seller-payment-method';
  static const String checkout = '/checkout';
  static const String sellerbottomNavbar = '/sellerbottomNavbar';
  static const String choosePlan = '/choose-plan';
  static const String profileEdit = '/profile-edit';
  static const String storeInformation = '/store-information';
  static const String updatePassword = '/update-password';
  static const String contactSupport = '/contact-support';
  static const String subscriptionPlan = '/subscription-plan';
  static const String orderDetails = '/order-details'; // seller order return
  static const String buyerOrderDetails = '/buyer-order-details';
  static const String requestRefund = '/request-refund';
  static const String addressAndPaymentInformation =
      '/address-and-payment-information';
  static const String businessInformation = '/business_information';
  static const String orderConfirmation = '/order_confirmation';
  static const String forgetPassword = '/forget-password';
  static const String verifyOtp = '/verify-otp';
  static const String setNewPassword = '/set-new-password';

  /// -- GetX Routes ------------------------------------------------------------
  static String getOnboardingScreen() => onboarding;
  static String getLetsGetStartScreen() => letsGetStart;

  static String getLoginScreen() => login;
  static String getSignupScreen() => signup;

  static String getRoleScreen() => role;

  static String getSellerHomeScreen() => sellerHome;
  static String getBuyerBottomNavBarScreen() => bottomNavBarScreen;
  static String getSellerBottomNavbar() => sellerbottomNavbar;
  static String getNotificationScreen() => notificationScreen;
  static String getPaymentScreen() => payment;
  static String getPaymentWebviewScreen() => paymentWebview;
  static String getCheckoutPaymentScreen() => checkoutPayment;
  static String getSellerPaymentMethodScreen() => sellerPaymentMethod;
  static String getCheckoutScreen() => checkout;

  static String getAddressAndPaymentInformationScreen() =>
      addressAndPaymentInformation;
  static String getBusinessInformationScreen() => businessInformation;
  static String getOrderConfirmationScreen() => orderConfirmation;

  static String getChoosePlan() => choosePlan;
  static String getProfileEdit() => profileEdit;
  static String getStoreInformation() => storeInformation;
  static String getUpdatePassword() => updatePassword;
  static String getContactSupport() => contactSupport;
  static String getSubscriptionPlan() => subscriptionPlan;
  static String getOrderDetails() => orderDetails;
  static String getBuyerOrderDetails() => buyerOrderDetails;
  static String getRequestRefundScreen() => requestRefund;
  static String getForgetPasswordScreen() => forgetPassword;
  static String getVerifyOtpScreen() => verifyOtp;
  static String getSetNewPasswordScreen() => setNewPassword;

  /// -- Routes Pages ------------------------------------------------------------
  static final routes = [
    GetPage(name: onboarding, page: () => OnboardingScreen()),
    GetPage(
      name: letsGetStart,
      page: () => const LetsGetScreen(),
      binding: BindingsBuilder(
        () {
          Get.lazyPut<LetsGetController>(() => LetsGetController());
        },
      ),
    ),
    GetPage(name: login, page: () => LoginScreen()),
    GetPage(name: signup, page: () => SignupScreen()),
    GetPage(name: role, page: () => SelectRoleScreen()),

    // GetPage(name: sellerHome, page: () => const SellerHome()),
    GetPage(name: bottomNavBarScreen, page: () => BottomNavbarScreen()),
    GetPage(name: sellerbottomNavbar, page: () => SellerBottomNavbar()),
    GetPage(name: notificationScreen, page: () => NotificationScreen()),
    GetPage(name: payment, page: () => BuyerPaymentScreen()),
    GetPage(name: paymentWebview, page: () => const PaymentWebviewScreen()),
    // GetPage(name: checkoutPayment, page: () => CheckoutPaymentScreen()),
    GetPage(name: sellerPaymentMethod, page: () => SellerPaymentMethodScreen()),
    // Note: CheckoutScreen requires checkoutData parameter, use Get.to() for navigation
    // GetPage(name: checkout, page: () => CheckoutScreen(checkoutData: checkoutData)),
    GetPage(name: sellerbottomNavbar, page: () => SellerBottomNavbar()),

    GetPage(
      name: addressAndPaymentInformation,
      page: () => const SellerAdressAndPaymentInformmation(),
    ),
    GetPage(name: businessInformation, page: () => BusinessInformationScreen()),
    GetPage(name: orderConfirmation, page: () => const OrderConfirmScreen()),

    GetPage(name: choosePlan, page: () => const ChoosePlanScreen()),
    GetPage(name: profileEdit, page: () => const ProfileEditScreen()),
    GetPage(name: storeInformation, page: () => const StoreInformationScreen()),
    GetPage(name: updatePassword, page: () => const UpdatePasswordScreen()),
    GetPage(name: contactSupport, page: () => const ContactSupportScreen()),
    GetPage(name: subscriptionPlan, page: () => const SubscriptionPlanScreen()),

    GetPage(
      name: buyerOrderDetails,
      page: () => BuyerOrderDetails.OrderDetailsScreen(
        orderId: Get.parameters['orderId'] ?? '',
      ),
    ),

    // Auth screens
    GetPage(name: forgetPassword, page: () => const ForgetPasswordScreen()),
    GetPage(name: verifyOtp, page: () => const VerifyOtpScreen()),
    GetPage(name: setNewPassword, page: () => const SetNewPasswordScreen()),
  ];
}
