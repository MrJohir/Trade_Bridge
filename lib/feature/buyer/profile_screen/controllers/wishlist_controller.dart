import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/models/product_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/feature/buyer/product_details/views/screens/product_details_screen.dart';

class WishlistController extends GetxController {
  static WishlistController get instance => Get.find<WishlistController>();

  /// -- Observable Variables
  final RxList<ProductModel> wishlistProducts = <ProductModel>[].obs;
  final RxList<int> selectedItems = <int>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isProcessing = false.obs;

  /// -- Network caller instance
  final NetworkCaller _networkCaller = NetworkCaller();

  @override
  void onInit() {
    super.onInit();
    loadWishlistProducts();
  }

  /// -- Load Wishlist Products from API
  Future<void> loadWishlistProducts() async {
    try {
      isLoading.value = true;

      // Get user ID from storage
      final userId = StorageService.userId;
      if (userId == null || userId.isEmpty) {
        Get.snackbar(
          'Error',
          'User authentication required. Please login again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.redError.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
        wishlistProducts.clear();
        return;
      }

      debugPrint('Loading wishlist for user: $userId');
      debugPrint('API URL: ${ApiConstant.getWishlistProductsUrl(userId)}');

      // Make API call to get wishlist products
      final response = await _networkCaller.getRequest(
        ApiConstant.getWishlistProductsUrl(userId),
      );

      debugPrint('Wishlist API Response: ${response.responseData}');

      if (response.isSuccess && response.responseData != null) {
        final data = response.responseData['data'];

        // Handle the new API response structure
        if (data != null && data['withlistProducts'] != null) {
          final productsList = data['withlistProducts'] as List;

          if (productsList.isNotEmpty) {
            // Convert API response to ProductModel list
            final products = <ProductModel>[];
            for (final productJson in productsList) {
              try {
                final product = ProductModel.fromJson(productJson);
                products.add(product);
              } catch (e) {
                debugPrint('Error parsing product: $e');
                // Continue with other products even if one fails
              }
            }
            wishlistProducts.assignAll(products);
            debugPrint('Loaded ${products.length} products to wishlist');
          } else {
            wishlistProducts.clear();
            debugPrint('No products found in wishlist');
          }
        } else {
          wishlistProducts.clear();
          debugPrint('Invalid response structure - no withlistProducts found');
        }
      } else {
        final errorMessage = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to load wishlist products';

        if (response.statusCode == 404) {
          // Handle empty wishlist gracefully
          wishlistProducts.clear();
          debugPrint('Wishlist is empty (404 response)');
        } else {
          Get.snackbar(
            'Error',
            errorMessage,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppColors.redError.withValues(alpha: 0.8),
            colorText: Colors.white,
          );
          wishlistProducts.clear();
        }
      }
    } catch (error) {
      debugPrint('Load wishlist error: $error');
      Get.snackbar(
        'Error',
        'Network error: Unable to load wishlist. Please check your connection.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.redError.withValues(alpha: 0.8),
        colorText: Colors.white,
        icon: const Icon(Icons.wifi_off, color: Colors.white),
      );
      wishlistProducts.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// -- Toggle Item Selection
  void toggleItemSelection(int index) {
    if (selectedItems.contains(index)) {
      selectedItems.remove(index);
    } else {
      selectedItems.add(index);
    }
  }

  /// -- Select All Items
  void selectAllItems() {
    selectedItems.clear();
    for (int i = 0; i < wishlistProducts.length; i++) {
      selectedItems.add(i);
    }
  }

  /// -- Deselect All Items
  void deselectAllItems() {
    selectedItems.clear();
  }

  /// -- Move Selected Items to Cart
  Future<void> moveSelectedToCart() async {
    if (selectedItems.isEmpty) {
      Get.snackbar(
        'Info',
        'Please select items to move to cart',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.orange00.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
      return;
    }

    try {
      isProcessing.value = true;
      Get.snackbar(
        'Moving to cart',
        'Please wait...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primaryColor.withValues(alpha: 0.8),
        colorText: AppColors.textColor,
        showProgressIndicator: true,
      );

      // Get user ID from storage
      final userId = StorageService.userId;
      if (userId == null || userId.isEmpty) {
        Get.snackbar(
          'Error',
          'User authentication required. Please login again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.redError.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
        return;
      }

      // Prepare cart items from selected products with validation
      final cartItems = <Map<String, dynamic>>[];
      final validProducts = <ProductModel>[];

      for (final index in selectedItems) {
        if (index < wishlistProducts.length) {
          final product = wishlistProducts[index];
          if (product.id != null && product.id!.isNotEmpty) {
            cartItems.add({
              'productId': product.id!,
              'price': product.price ?? 0,
              'quantity': 1,
              'image': product.productImages?.isNotEmpty == true
                  ? product.productImages!.first
                  : 'default-image.jpg',
            });
            validProducts.add(product);
          }
        }
      }

      if (cartItems.isEmpty) {
        Get.snackbar(
          'Error',
          'No valid products selected for cart',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.redError.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
        return;
      }

      // Prepare request body
      final requestBody = {'userId': userId, 'items': cartItems};

      debugPrint('Move to Cart API Request - URL: ${ApiConstant.addToCartUrl}');
      debugPrint('Move to Cart API Request - Body: $requestBody');

      // Make API call to add to cart
      final response = await _networkCaller.postRequest(
        ApiConstant.addToCartUrl,
        body: requestBody,
      );

      debugPrint('Move to Cart API Response: ${response.responseData}');

      if (response.isSuccess) {
        Get.snackbar(
          'Success',
          '${validProducts.length} item(s) moved to cart',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.green81.withValues(alpha: 0.8),
          colorText: Colors.white,
          icon: const Icon(Icons.shopping_cart, color: Colors.white),
        );

        // Remove selected items from wishlist after successful cart addition
        await removeSelectedItems(showSuccessMessage: false);
      } else {
        final errorMessage = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to move items to cart';
        Get.snackbar(
          'Error',
          errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.redError.withValues(alpha: 0.8),
          colorText: Colors.white,
          icon: const Icon(Icons.error_outline, color: Colors.white),
        );
      }
    } catch (error) {
      debugPrint('Move to cart error: $error');
      Get.snackbar(
        'Error',
        'Network error: Unable to move items to cart. Please check your connection.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.redError.withValues(alpha: 0.8),
        colorText: Colors.white,
        icon: const Icon(Icons.wifi_off, color: Colors.white),
      );
    } finally {
      isProcessing.value = false;
    }
  }

  /// -- Remove Selected Items from Wishlist
  Future<void> removeSelectedItems({bool showSuccessMessage = true}) async {
    if (selectedItems.isEmpty) {
      if (showSuccessMessage) {
        Get.snackbar(
          'Info',
          'Please select items to remove',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.orange00.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
      }
      return;
    }

    try {
      if (!isProcessing.value) {
        isProcessing.value = true;
        if (showSuccessMessage) {
          Get.snackbar(
            'Removing',
            'Please wait...',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppColors.primaryColor.withValues(alpha: 0.8),
            colorText: Colors.white,
            showProgressIndicator: true,
          );
        }
      }

      // Get user ID from storage
      final userId = StorageService.userId;
      if (userId == null || userId.isEmpty) {
        Get.snackbar(
          'Error',
          'User authentication required. Please login again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.redError.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
        return;
      }

      // Get selected product IDs with validation
      final selectedProductIds = <String>[];
      for (final index in selectedItems) {
        if (index < wishlistProducts.length) {
          final productId = wishlistProducts[index].id;
          if (productId != null && productId.isNotEmpty) {
            selectedProductIds.add(productId);
          }
        }
      }

      if (selectedProductIds.isEmpty) {
        Get.snackbar(
          'Error',
          'No valid products selected for removal',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.redError.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
        return;
      }

      // Prepare request body according to API specification
      final requestBody = {'userId': userId, 'productIds': selectedProductIds};

      debugPrint('Remove API Request - URL: ${ApiConstant.removeFromWishlistUrl}');
      debugPrint('Remove API Request - Body: $requestBody');

      // Make API call to remove from wishlist using DELETE method
      final response = await _networkCaller.deleteRequest(
        ApiConstant.removeFromWishlistUrl,
        body: requestBody,
      );

      debugPrint('Remove API Response: ${response.responseData}');

      if (response.isSuccess) {
        // Remove items from local list (sort indices in descending order)
        final sortedIndices = List<int>.from(selectedItems)
          ..sort((a, b) => b.compareTo(a));

        for (final index in sortedIndices) {
          if (index < wishlistProducts.length) {
            wishlistProducts.removeAt(index);
          }
        }

        // Clear selection
        selectedItems.clear();

        if (showSuccessMessage) {
          Get.snackbar(
            'Success',
            '${sortedIndices.length} item(s) removed from wishlist',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppColors.primaryColor.withValues(alpha: 0.8),
            colorText: Colors.white,
            icon: const Icon(Icons.check_circle, color: Colors.white),
          );
        }
      } else {
        final errorMessage = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to remove items from wishlist';
        Get.snackbar(
          'Error',
          errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.redError.withValues(alpha: 0.8),
          colorText: Colors.white,
          icon: const Icon(Icons.error_outline, color: Colors.white),
        );
      }
    } catch (error) {
      debugPrint('Remove items error: $error');
      Get.snackbar(
        'Error',
        'Network error: Unable to remove items. Please check your connection.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.redError.withValues(alpha: 0.8),
        colorText: Colors.white,
        icon: const Icon(Icons.wifi_off, color: Colors.white),
      );
    } finally {
      if (!isProcessing.value || showSuccessMessage) {
        isProcessing.value = false;
      }
    }
  }

  /// -- Remove Single Item from Wishlist
  Future<void> removeItem(int index) async {
    if (index < 0 || index >= wishlistProducts.length) {
      Get.snackbar(
        'Error',
        'Invalid item selection',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.redError.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
      return;
    }

    try {
      isProcessing.value = true;
      Get.snackbar(
        'Removing',
        'Please wait...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primaryColor.withValues(alpha: 0.8),
        colorText: AppColors.textColor,
        showProgressIndicator: true,
      );

      // Get user ID from storage
      final userId = StorageService.userId;
      if (userId == null || userId.isEmpty) {
        Get.snackbar(
          'Error',
          'User authentication required. Please login again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.redError.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
        return;
      }

      final product = wishlistProducts[index];
      if (product.id == null || product.id!.isEmpty) {
        Get.snackbar(
          'Error',
          'Invalid product selected',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.redError.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
        return;
      }

      // Prepare request body according to API specification
      final requestBody = {
        'userId': userId,
        'productIds': [product.id!],
      };

      debugPrint(
        'Remove Single Item API Request - URL: ${ApiConstant.removeFromWishlistUrl}',
      );
      debugPrint('Remove Single Item API Request - Body: $requestBody');

      // Make API call to remove from wishlist using DELETE method
      final response = await _networkCaller.deleteRequest(
        ApiConstant.removeFromWishlistUrl,
        body: requestBody,
      );

      debugPrint('Remove Single Item API Response: ${response.responseData}');

      if (response.isSuccess) {
        wishlistProducts.removeAt(index);

        // Remove from selected items if it was selected
        selectedItems.remove(index);

        // Adjust selected indices that are greater than the removed index
        final updatedIndices = <int>[];
        for (final selectedIndex in selectedItems) {
          if (selectedIndex > index) {
            updatedIndices.add(selectedIndex - 1);
          } else {
            updatedIndices.add(selectedIndex);
          }
        }
        selectedItems.assignAll(updatedIndices);

        Get.snackbar(
          'Success',
          'Item removed from wishlist',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.green81.withValues(alpha: 0.8),
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
      } else {
        final errorMessage = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to remove item from wishlist';
        Get.snackbar(
          'Error',
          errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.redError.withValues(alpha: 0.8),
          colorText: Colors.white,
          icon: const Icon(Icons.error_outline, color: Colors.white),
        );
      }
    } catch (error) {
      debugPrint('Remove item error: $error');
      Get.snackbar(
        'Error',
        'Network error: Unable to remove item. Please check your connection.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.redError.withValues(alpha: 0.8),
        colorText: Colors.white,
        icon: const Icon(Icons.wifi_off, color: Colors.white),
      );
    } finally {
      isProcessing.value = false;
    }
  }

  /// -- Add Item to Cart
  Future<void> addToCart(int index) async {
    try {
      isProcessing.value = true;
      Get.snackbar('Adding to cart', 'Please wait...');

      // Get user ID from storage
      final userId = StorageService.userId;
      if (userId == null) {
        Get.snackbar('Error', 'User not logged in');
        return;
      }

      final product = wishlistProducts[index];
      if (product.id == null) {
        Get.snackbar('Error', 'Invalid product');
        return;
      }

      // Prepare cart item
      final cartItem = {
        'productId': product.id,
        'price': product.price ?? 0,
        'quantity': 1,
        'image': product.productImages?.isNotEmpty == true
            ? product.productImages!.first
            : 'default-image.jpg',
      };

      // Prepare request body
      final requestBody = {
        'userId': userId,
        'items': [cartItem],
      };

      // Make API call to add to cart
      final response = await _networkCaller.postRequest(
        ApiConstant.addToCartUrl,
        body: requestBody,
      );

      if (response.isSuccess) {
        Get.snackbar('Success', 'Item added to cart');
      } else {
        Get.snackbar('Error', response.errorMessage);
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to add to cart: ${error.toString()}');
    } finally {
      isProcessing.value = false;
    }
  }

  /// -- Navigate to Product Detail
  void onProductTap(int index) {
    if (index < 0 || index >= wishlistProducts.length) {
      Get.snackbar(
        'Error',
        'Invalid product selection',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.redError.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
      return;
    }

    final product = wishlistProducts[index];
    if (product.id == null || product.id!.isEmpty) {
      Get.snackbar(
        'Error',
        'Product information not available',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.redError.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
      return;
    }

    debugPrint('Navigate to product: ${product.name} (ID: ${product.id})');

    // Navigate to product details screen with product ID
    Get.to(
      () => ProductDetailsScreen(productId: product.id!),
      transition: Transition.rightToLeft,
      duration: const Duration(milliseconds: 300),
    );
  }

  /// -- Refresh Wishlist
  Future<void> refreshWishlist() async {
    selectedItems.clear();
    await loadWishlistProducts();
  }
}
