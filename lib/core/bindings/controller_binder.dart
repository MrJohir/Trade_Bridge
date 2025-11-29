import 'package:get/get.dart';
import 'package:hamdann71/core/services/app_initialization_service.dart';
import 'package:hamdann71/feature/buyer/bottom_nav_bar/controllers/bottom_nav_bar_controller.dart';
import 'package:hamdann71/feature/buyer/home_screen/controllers/buyer_home_screen_controller.dart';
import 'package:hamdann71/feature/buyer/notification/controllers/notification_conrtoller.dart';
import 'package:hamdann71/feature/buyer/payment/controllers/payment_controller.dart';
import 'package:hamdann71/feature/buyer/cart/controllers/cart_controller.dart';
import 'package:hamdann71/feature/buyer/checkout/controllers/checkout_controller.dart';
import 'package:hamdann71/feature/buyer/product_category_details/controllers/product_category_details_controller.dart';
import 'package:hamdann71/feature/buyer/product_details/controllers/product_details_controller.dart';
import 'package:hamdann71/feature/buyer/request_and_refund/controller/request_refund_controller.dart';
import 'package:hamdann71/feature/buyer/order/controllers/order_details_controller.dart';
import 'package:hamdann71/feature/common/auth/controller/login_controller.dart';
import 'package:hamdann71/feature/common/auth/controller/token_controller.dart';
import 'package:hamdann71/feature/common/auth/controller/forget_password_controller.dart';
import 'package:hamdann71/feature/common/auth/controller/verify_otp_controller.dart';
import 'package:hamdann71/feature/common/auth/controller/set_new_password_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/profile_edit/controllers/profile_edit_controller.dart';
import 'package:hamdann71/feature/seller/product/add_product/controller/add_product_controller.dart';
import 'package:hamdann71/feature/seller/product/add_product/controller/add_product_api_controller.dart';
import 'package:hamdann71/feature/seller/product/add_product/controller/productfeild_controller.dart';
import 'package:hamdann71/feature/seller/product/add_product/controller/add_product_category_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/analytics/controller/single_seller_promotion_controller.dart';
import 'package:hamdann71/feature/seller/pricing_plan/choose_plan/controllers/choose_plan_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/subscription_plan/controllers/subscription_plan_controller.dart';

/// Global controller bindings for the application
class ControllerBinder extends Bindings {
  @override
  void dependencies() {
    // App Initialization Service (must be first)
    Get.putAsync<AppInitializationService>(
      () async => AppInitializationService(),
    );

    // Token Controller (for JWT token management)
    Get.put<TokenController>(TokenController(), permanent: true);

    // Payment Controller
    Get.lazyPut<PaymentController>(() => PaymentController(), fenix: true);

    // Cart Controller
    Get.lazyPut<CartController>(() => CartController(), fenix: true);

    // Checkout Controller
    Get.lazyPut<CheckoutController>(() => CheckoutController(), fenix: true);

    // Product Details Controller
    Get.lazyPut<ProductDetailsController>(
      () => ProductDetailsController(),
      fenix: true,
    );

    // Bottom Navigation Controllers
    Get.lazyPut<BottomNavbarController>(
      () => BottomNavbarController(),
      fenix: true,
    );
    Get.lazyPut<ProductCategoryDetailsController>(
      () => ProductCategoryDetailsController(),
      fenix: true,
    );
    Get.lazyPut<BuyerHomeScreenController>(
      () => BuyerHomeScreenController(),
      fenix: true,
    );
    Get.lazyPut<NotificationController>(
      () => NotificationController(),
      fenix: true,
    );
    Get.lazyPut<LoginController>(
      () => LoginController(),
      fenix: true,
    );

    // Auth Controllers
    Get.lazyPut<ForgetPasswordController>(
      () => ForgetPasswordController(),
      fenix: true,
    );
    Get.lazyPut<VerifyOtpController>(
      () => VerifyOtpController(),
      fenix: true,
    );
    Get.lazyPut<SetNewPasswordController>(
      () => SetNewPasswordController(),
      fenix: true,
    );

    // Request Refund Controller
    Get.lazyPut<RequestRefundController>(
      () => RequestRefundController(),
      fenix: true,
    );

    // Order Details Controller
    Get.lazyPut<OrderDetailsController>(
      () => OrderDetailsController(),
      fenix: true,
    );

    // Profile Edit Controller
    Get.lazyPut<ProfileEditController>(
      () => ProfileEditController(),
      fenix: true,
    );

    // Add Product Controllers
    Get.lazyPut<ProductController>(
      () => ProductController(),
      fenix: true,
    );
    Get.lazyPut<AddProductApiController>(
      () => AddProductApiController(),
      fenix: true,
    );
    Get.lazyPut<ProductFieldController>(
      () => ProductFieldController(),
      fenix: true,
    );
    Get.lazyPut<AddProductCategoryController>(
      () => AddProductCategoryController(),
      fenix: true,
    );

    // Analytics Controllers
    Get.lazyPut<SingleSellerPromotionController>(
      () => SingleSellerPromotionController(),
      fenix: true,
    );

    // Subscription Plan Controllers
    Get.lazyPut<ChoosePlanController>(
      () => ChoosePlanController(),
      fenix: true,
    );
    Get.lazyPut<SubscriptionPlanController>(
      () => SubscriptionPlanController(),
      fenix: true,
    );
    
    // Get.lazyPut<ProfileController>(
    //   () => ProfileController(),
    //   fenix: true,
    // );
  }
}
