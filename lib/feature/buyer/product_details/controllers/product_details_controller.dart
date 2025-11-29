import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/models/product_model.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/buyer/checkout/models/checkout_item_model.dart';
import 'package:hamdann71/feature/buyer/checkout/views/screen/checkout_screen.dart';
import 'package:logger/web.dart';

class ProductDetailsController extends GetxController {
  static ProductDetailsController get instance => Get.find();

  // Product data
  final Rx<ProductModel?> product = Rx<ProductModel?>(null);
  final RxBool isLoading = false.obs;
  String errorMessage = '';

  // Store current product ID for operations like adding reviews
  String? currentProductId;

  // Selected image index for big image display
  final RxInt selectedImageIndex = 0.obs;

  // Quantity control
  final RxInt quantity = 1.obs;

  // Color selection (index based)
  final RxInt selectedColorIndex = 0.obs;

  // Size selection (index based)
  final RxInt selectedSizeIndex = 0.obs;

  final RxBool isFavorite = false.obs;

  @override
  void onInit() {
    super.onInit();
    AppLoggerHelper.info('ProductDetailsController initialized');
  }

  /// Initialize controller with product ID and fetch details
  Future<void> initializeWithProductId(String productId) async {
    debugPrint(
      '🔄 Initializing ProductDetailsController with productId: $productId',
    );
    currentProductId = productId;

    await fetchProductDetails(productId);
    await checkIsWishList();
  }

  // Sample product images (fallback if API doesn't return images)
  final List<String> productImagesss = [
    'https://images.unsplash.com/photo-1544947950-fa07a98d237f?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    'https://images.unsplash.com/photo-1542291026-7eec264c27ff?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    'https://images.unsplash.com/photo-1549298916-b41d501d3772?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
  ].obs;

  // Get product images from API or fallback
  List<String> get productImages {
    if (product.value?.productImages != null &&
        product.value!.productImages!.isNotEmpty) {
      return product.value!.productImages!;
    }
    return productImagesss;
  }

  /// Change selected image when thumbnail is tapped
  void changeSelectedImage(int index) {
    selectedImageIndex.value = index;
  }

  /// Increment quantity
  void incrementQuantity() {
    quantity.value++;
  }

  /// Decrement quantity
  void decrementQuantity() {
    if (quantity.value > 1) {
      quantity.value--;
    }
  }

  /// Change selected color
  void changeSelectedColor(int index) {
    selectedColorIndex.value = index;
  }

  /// Change selected size
  void changeSelectedSize(int index) {
    selectedSizeIndex.value = index;
  }

  void toggleIsFavorite() async {
    // Get current product ID
    if (currentProductId == null) {
      EasyLoading.showError('Product not found');
      AppLoggerHelper.error('Cannot toggle favorite: currentProductId is null');
      return;
    }

    // Store original state for rollback if API fails
    final bool originalState = isFavorite.value;

    // Toggle favorite status immediately in UI
    isFavorite.value = !isFavorite.value;

    // Call API to sync with backend
    final bool apiSuccess = await addToWishList();

    // If API call failed, rollback the UI state
    if (!apiSuccess) {
      isFavorite.value = originalState;
    }
  }

  /// Add or remove product from wishlist
  Future<bool> addToWishList() async {
    try {
      AppLoggerHelper.info(
        'Adding/Removing product to/from wishlist: $currentProductId, isWishlisted: $isFavorite',
      );

      final String userId = StorageService.userId!;

      final ResponseData response = await NetworkCaller().postRequest(
        ApiConstant.addToWishListUrl,
        body: {"userId": userId, "productId": currentProductId},
      );

      debugPrint(
        '📥 Wishlist API Response of add to wishlist: ${response.responseData}',
      );
      debugPrint('📥 Response success: ${response.isSuccess}');

      if (response.isSuccess) {
        // Extract isWishlisted from the nested data structure
        // final bool apiIsWishlisted = response.responseData['data']['isWishlisted'] ?? false;

        // Update the local state with API response
        // isFavorite.value = apiIsWishlisted;

        // AppLoggerHelper.info('Wishlist updated successfully: $apiIsWishlisted');
        return true;
      } else {
        EasyLoading.showError(response.errorMessage);
        AppLoggerHelper.error(
          'Failed to update wishlist: ${response.errorMessage}',
        );
        return false;
      }
    } catch (error) {
      EasyLoading.showError('Failed to update wishlist');
      AppLoggerHelper.error('AddToWishList error', error);
      return false;
    }
  }

  Future<void> checkIsWishList() async {
    try {
      AppLoggerHelper.info(
        'Checking if product is in wishlist: $currentProductId',
      );

      final String userId = StorageService.userId!;

      final ResponseData response = await NetworkCaller().postRequest(
        ApiConstant.checkIsWishListUrl,
        body: {"userId": userId, "productId": currentProductId},
      );

      AppLoggerHelper.warning(
        '📥 Check Wishlist API Response: ${response.responseData}',
      );
      AppLoggerHelper.warning('📥 Response success: ${response.isSuccess}');

      if (response.isSuccess) {
        // Extract isWishlisted from the nested data structure
        final bool apiIsWishlisted =
            response.responseData['data']['isWishlisted'] ?? false;

        // Update the local state with API response
        isFavorite.value = apiIsWishlisted;

        AppLoggerHelper.info(
          'Wishlist status fetched successfully: $apiIsWishlisted',
        );
      } else {
        EasyLoading.showError(response.errorMessage);
        AppLoggerHelper.error(
          'Failed to fetch wishlist status: ${response.errorMessage}',
        );
      }
    } catch (error) {
      EasyLoading.showError('Failed to fetch wishlist status');
      AppLoggerHelper.error('CheckIsWishList error', error);
    }
  }

  /// Fetch product details from API
  Future<void> fetchProductDetails(String productId) async {
    debugPrint('🚀 fetchProductDetails called with productId: $productId');
    try {
      isLoading.value = true;
      currentProductId = productId; // Store the current product ID
      debugPrint('✅ Set currentProductId: $currentProductId');
      debugPrint('✅ Set isLoading: true');
      AppLoggerHelper.info('Fetching product details for ID: $productId');
      // EasyLoading.show(status: 'Loading product...');

      final String apiUrl = ApiConstant.productDetailsUrl(productId);
      debugPrint('🌐 API URL: $apiUrl');

      final ResponseData response = await NetworkCaller().getRequest(
        ApiConstant.productDetailsUrl(productId),
      );

      debugPrint('📥 API Response received');
      debugPrint('📥 Response success: ${response.isSuccess}');
      debugPrint('📥 Response status code: ${response.statusCode}');
      Logger().w('API Response of product details: ${response.responseData}');

      if (response.isSuccess) {
        product.value = ProductModel.fromJson(response.responseData['data']);
        isFavorite.value = product.value?.isWishlisted ?? false;
        EasyLoading.dismiss();
      } else {
        errorMessage = response.errorMessage;
        EasyLoading.showError(errorMessage);
        AppLoggerHelper.error('Failed to fetch product details: $errorMessage');
      }
    } catch (error) {
      errorMessage = 'Failed to load product';
      EasyLoading.showError(errorMessage);
      AppLoggerHelper.error('FetchProductDetails error', error);
    } finally {
      isLoading.value = false;
    }
  }

  /// Add review to product
  Future<void> addReview({
    required String productId,
    required double rating,
    required String comment,
  }) async {
    try {
      AppLoggerHelper.info('Adding review for product ID: $productId');
      EasyLoading.show(status: 'Submitting review...');

      // Temporary userId as specified
      final String userId = StorageService.userId!;

      final ResponseData response = await NetworkCaller().putRequest(
        ApiConstant.productAddReviewUrl(productId),
        body: {
          'userId': userId,
          'rating': rating.toString(),
          'comment': comment,
        },
      );

      if (response.isSuccess) {
        EasyLoading.showSuccess('Review added successfully!');
        // Refresh product details to get updated reviews
        await fetchProductDetails(productId);
      } else {
        EasyLoading.showError(response.errorMessage);
        AppLoggerHelper.error('Failed to add review: ${response.errorMessage}');
      }
    } catch (error) {
      EasyLoading.showError('Failed to submit review');
      AppLoggerHelper.error('AddReview error', error);
    }
  }

  /// Add to cart
  Future<void> addToCart() async {
    final double finalPrice = product.value!.hasNewPriceKey
        ? (product.value!.newPrice ?? 0.0)
        : (product.value!.hasPriceKey ? (product.value!.price ?? 0.0) : 0.0);
    try {
      // Validate required data
      if (currentProductId == null) {
        EasyLoading.showError('Product not found');
        AppLoggerHelper.error('Cannot add to cart: currentProductId is null');
        return;
      }

      if (StorageService.userId == null) {
        EasyLoading.showError('Please login to add items to cart');
        AppLoggerHelper.error('Cannot add to cart: userId is null');
        return;
      }

      if (product.value == null) {
        EasyLoading.showError('Product information not available');
        AppLoggerHelper.error('Cannot add to cart: product data is null');
        return;
      }
      final String userId = StorageService.userId!;

      AppLoggerHelper.info('Adding product to cart: $currentProductId');
      AppLoggerHelper.info('Current user ID: $userId');
      EasyLoading.show(status: 'Adding to cart...');

      // Prepare request body
      final Map<String, dynamic> requestBody = {
        'userId': userId,
        'items': [
          {
            'productId': currentProductId,
            'price': finalPrice,
            'quantity': quantity.value,
            'image': productImages.isNotEmpty ? productImages.first : '',
          },
        ],
      };

      debugPrint('🛒 Add to cart request body: $requestBody');

      final ResponseData response = await NetworkCaller().postRequest(
        ApiConstant.addToCartUrl,
        body: requestBody,
      );

      debugPrint(
        '📥 Add to cart API Response of add to cart: ${response.responseData}',
      );
      debugPrint('📥 Response isSuccess: ${response.isSuccess}');
      debugPrint('📥 Response statusCode: ${response.statusCode}');
      debugPrint('📥 Response errorMessage: ${response.errorMessage}');

      // Check if request was successful based on status code (200-299) and response data

      if (response.responseData['success'] == false) {
        EasyLoading.showError(
          response.responseData['message'] ?? 'Failed to add to cart',
        );
        AppLoggerHelper.error(
          'Failed to add to cart: ${response.errorMessage}',
        );
        return;
      }
      if (response.statusCode >= 200 && response.statusCode < 300) {
        EasyLoading.showSuccess('Added to cart successfully!');
        AppLoggerHelper.info('Product added to cart successfully');
      } else {
        EasyLoading.showError(
          response.errorMessage.isNotEmpty
              ? response.errorMessage
              : 'Failed to add to cart',
        );
        AppLoggerHelper.error(
          'Failed to add to cart: ${response.errorMessage}',
        );
      }
    } catch (error) {
      EasyLoading.showError('Failed to add to cart');
      AppLoggerHelper.error('AddToCart error', error);
    }
  }

  /// Buy now - Direct checkout
  Future<void> buyNow() async {
    try {
      // Validate required data
      if (currentProductId == null) {
        EasyLoading.showError('Product not found');
        AppLoggerHelper.error('Cannot buy now: currentProductId is null');
        return;
      }

      if (StorageService.userId == null) {
        EasyLoading.showError('Please login to buy products');
        AppLoggerHelper.error('Cannot buy now: userId is null');
        return;
      }

      if (product.value == null) {
        EasyLoading.showError('Product information not available');
        AppLoggerHelper.error('Cannot buy now: product data is null');
        return;
      }

      AppLoggerHelper.info('Initiating buy now for product: $currentProductId');

      // Create checkout data for direct product purchase

      final CheckoutData checkoutData = CheckoutData.fromProduct(
        product: product.value!,
        quantity: quantity.value,
        selectedColor:
            product.value!.availableColors != null &&
                product.value!.availableColors!.isNotEmpty &&
                selectedColorIndex.value <
                    product.value!.availableColors!.length
            ? product.value!.availableColors![selectedColorIndex.value]
            : null,
        selectedSize:
            product.value!.availableSizes != null &&
                product.value!.availableSizes!.isNotEmpty &&
                selectedSizeIndex.value < product.value!.availableSizes!.length
            ? product.value!.availableSizes![selectedSizeIndex.value]
            : null,
      );

      AppLoggerHelper.info(
        'Navigating to checkout with ${checkoutData.items.length} items',
      );
      AppLoggerHelper.info('Total amount: ${checkoutData.totalAmount}');

      // Navigate to checkout screen
      Get.to(() => CheckoutScreen(checkoutData: checkoutData));
    } catch (error) {
      EasyLoading.showError('Failed to proceed to checkout');
      AppLoggerHelper.error('BuyNow error', error);
    }
  }
}
