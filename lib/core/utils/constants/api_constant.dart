class ApiConstant {
//   static const String baseUrl = "http://13.48.169.245:5000/api/v1/";
  static const String baseUrl = "https://hamdann-backend.onrender.com/api/v1/";

  static String productCategoryDetailsUrl(String categoryName) =>
      "${baseUrl}product/getSingleCategory/$categoryName";
  static String productDetailsUrl(String productId) =>
      "${baseUrl}product/getSingle/$productId";

  static String orderDetailsUrl(String orderId) =>
      "${baseUrl}order/get-single/$orderId";
  static String buyerOrderDetailsUrl(String orderId) =>
      "${baseUrl}order/get-single/$orderId";

  // order/get-single/68f0996af31b4070bbe87292

  static String productAddReviewUrl(String productId) =>
      "${baseUrl}product/addReview/$productId";

  static String cancelOrderUrl(String orderId) =>
      "${baseUrl}order/update-status/$orderId";

  // order/update-status/68eb46bf6118979d494b794d

  static String refundRequestDetailsUrl(String orderId) =>
      "${baseUrl}request-refund/$orderId";

  static String acceptRefundRequestUrl(String requestId) =>
      "${baseUrl}request-refund/$requestId/accept";

  static String declineRefundRequestUrl(String requestId) =>
      "${baseUrl}request-refund/$requestId/reject";

  static const String addToWishListUrl = "${baseUrl}wishListProducts/add";
  static const String sendRefreshTokenUrl = "${baseUrl}auth/refresh-token";
  static const String getAllCategoriesUrl = "${baseUrl}category/getAll";
  static const String sendLogoutUrl = "${baseUrl}auth/logout";
  static const String checkIsWishListUrl =
      "${baseUrl}wishListProducts/check/isWishlist";
  static const String requestRefundUrl = "${baseUrl}request-refund/create";
  static const String sellerPaymentUrl =
      "${baseUrl}payment/checkout/subscription";
  static const String subscriptionPlansUrl =
      "${baseUrl}subscription-plan/getAll";

  static String updateProductUrl(String productId) =>
      "${baseUrl}product/update/$productId";
  static String productInventoryUrl(String productId) =>
      "${baseUrl}product/inventory/$productId";
  static String updateProductQuantityUrl(String productId) =>
      "${baseUrl}product/updateQuantity/$productId";
  static String productStatsUrl(String productId) =>
      "${baseUrl}product/product-stats/$productId";

  static String salesTrendsUrl(String sellerId) =>
      "${baseUrl}product/sales-trends/$sellerId";

  static String singleSellerStatisticsUrl(String sellerId) =>
      "${baseUrl}order/seller/statistics/$sellerId";

  static String getAllCartItemsUrl(String userId) =>
      "${baseUrl}cart/get-single/$userId";
  static String getWishlistProductsUrl(String userId) =>
      "${baseUrl}wishListProducts/get-single-user/$userId";

  static String getSinglePromotionProductsUrl(String promotionId) =>
      "${baseUrl}promotion/single/$promotionId";
  static String singleSellerAnalyticsUrl(String sellerId) =>
      "${baseUrl}promotion/Single-seller-analytics/$sellerId";
  static String addViewsUrl(String promotionId) =>
      "${baseUrl}promotion/view/$promotionId";
  static String singlePromotionAnalyticsUrl(String promotionId) =>
      "${baseUrl}promotion/analytics/$promotionId";

  static const String removeFromWishlistUrl =
      "${baseUrl}wishListProducts/remove";

  static String sellerProductsUrl(String sellerId, {String? search}) {
    final base = "${baseUrl}product/getUserProduct/$sellerId";
    if (search == null || search.trim().isEmpty) {
      return base;
    }
    final encodedQuery = Uri.encodeQueryComponent(search.trim());
    return "$base?search=$encodedQuery";
  }

  static const String paymentCheckoutStripeUrl = "${baseUrl}payment/checkout";

  static const String paymentCheckoutDirectPaymentUrl =
      "${baseUrl}payment/checkout-direct-payment/create";
  static const String sellerSubscriptionCreateUrl =
      "${baseUrl}payment/subscription/create";
  static String sellerRecentOrdersUrl(
    String sellerId, {
    int? page,
    int? limit,
  }) {
    final base = "${baseUrl}order/seller/recent/$sellerId";
    final queryParameters = <String, String>{};
    if (page != null) queryParameters['page'] = page.toString();
    if (limit != null) queryParameters['limit'] = limit.toString();
    if (queryParameters.isEmpty) {
      return base;
    }
    final uri = Uri.parse(base).replace(queryParameters: queryParameters);
    return uri.toString();
  }

  static String getAllNotificationsUrl(String userId) =>
      "${baseUrl}notification/getAll/$userId";

  static String getFilteredProductsUrl(
    String categoryName,
    String filterOption,
  ) => "${baseUrl}product/getSingleCategory/$categoryName";

  static String getSearchProductsUrl(String categoryName) =>
      "${baseUrl}product/getSingleCategory/$categoryName";

  static String sellerBestSellingProductsUrl(
    String sellerId, {
    int? page,
    int? limit,
  }) {
    final base = "${baseUrl}product/getSellerBestSelling/$sellerId";
    final queryParameters = <String, String>{};
    if (page != null) queryParameters['page'] = page.toString();
    if (limit != null) queryParameters['limit'] = limit.toString();
    if (queryParameters.isEmpty) {
      return base;
    }
    final uri = Uri.parse(base).replace(queryParameters: queryParameters);
    return uri.toString();
  }

  static String sellerOrdersUrl(String sellerId) =>
      "${baseUrl}order/seller/$sellerId";
  static String sellerOrderStatsUrl(String sellerId) =>
      "${baseUrl}order/seller-statistics/$sellerId";
  static String sellerOrderStatusCountsUrl(String sellerId) =>
      "${baseUrl}order/order-status-counts/$sellerId";
  static String sellerMarketingPromotionsUrl(String sellerId) =>
      "${baseUrl}promotion/singl_user_promotioin/$sellerId";

  static String getSingleSellerPromotionUrl(String sellerId) =>
      "${baseUrl}promotion/singl_user_promotioin/$sellerId";

  static String sellerInventoryStatusUrl(String sellerId) =>
      "${baseUrl}product/inventory-status/$sellerId";
  static String promotionDetailsUrl(String promotionId) =>
      "${baseUrl}promotion/single/$promotionId";
  static String updatePromotionUrl(String promotionId) =>
      "${baseUrl}promotion/update/$promotionId";
  static String pausePromotionUrl(String promotionId) =>
      "${baseUrl}promotion/pause/$promotionId";
  static String stripeRefundUrl = "${baseUrl}payment/stripe/refund";

  static const String bestSellingProductsUrl =
      "${baseUrl}product/getBestSelling";
  static const String newArrivalProductsUrl =
      "${baseUrl}product/getNewArrivals";
  static const String saveFcmTokenUrl = "${baseUrl}user/save-fcm-token";
  static const String promotionalBannersUrl = "${baseUrl}promotion/getAll";
  static const String createPromotionUrl = "${baseUrl}promotion/create";

  static const String addToCartUrl = "${baseUrl}cart/create";
  static const String createOrderUrl = "${baseUrl}order/create";

  static const String forgetPasswordUrl = "${baseUrl}auth/forgot-password";
  static const String verifyOtpUrl = "${baseUrl}auth/verify-code";
  static const String setNewPasswordUrl = "${baseUrl}auth/reset-password";

  static const String login = "auth/login";
  static const String signup = "user/create";
  static const String changePassword = "auth/change-password";
  static const String googleLoginEndpoint = "user/googleAuthLogin";

  static const String myProfile = "user/myProfile";
  static String updateProfile(String userId) => "user/update/$userId";
  static String updateStoreInfo(String userId) => "user/update/$userId";

  static const String createSupportTicket = "support/create";
}
