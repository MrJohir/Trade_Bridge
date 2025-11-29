import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/buyer/cart/models/cart_model.dart';

class CartController extends GetxController {
  static CartController get instance => Get.find();

  final RxList<SellerCart> sellerCarts = <SellerCart>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool showCheckout = true.obs;
  final RxString selectedSellerId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadCartItems();
  }

  List<CartItem> get cartItems {
    return sellerCarts.expand((seller) => seller.items).toList();
  }

  Future<void> loadCartItems() async {
    try {
      if (StorageService.userId == null) {
        AppLoggerHelper.error('Cannot load cart: userId is null');
        EasyLoading.showError('Please login to view cart');
        return;
      }

      isLoading.value = true;
      AppLoggerHelper.info(
        'Fetching cart items for user: ${StorageService.userId}',
      );

      final ResponseData response = await NetworkCaller().getRequest(
        ApiConstant.getAllCartItemsUrl(StorageService.userId!),
      );

      AppLoggerHelper.info(
        'Cart API Response - StatusCode: ${response.statusCode}',
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          if (response.responseData != null) {
            AppLoggerHelper.info(
              'Raw API response type: ${response.responseData.runtimeType}',
            );

            final cartResponse = CartResponseModel.fromJson(
              response.responseData,
            );
            
            sellerCarts.value = cartResponse.sellerCarts;

            for (var sellerCart in sellerCarts) {
              for (var item in sellerCart.items) {
                item.isSelected = false;
              }
            }

            AppLoggerHelper.info(
              'Cart items loaded successfully: ${sellerCarts.length} sellers, ${cartItems.length} total items',
            );
          } else {
            AppLoggerHelper.error('API response data is null');
            sellerCarts.clear();
            EasyLoading.showError('No cart data received');
          }
        } catch (parseError) {
          AppLoggerHelper.error('Error parsing cart data', parseError);
          EasyLoading.showError('Failed to parse cart data');
          sellerCarts.clear();
        }
      } else {
        AppLoggerHelper.error(
          'Failed to load cart items - Status: ${response.statusCode}, Error: ${response.errorMessage}',
        );
        EasyLoading.showError(
          response.errorMessage.isNotEmpty
              ? response.errorMessage
              : 'Failed to load cart items',
        );
        sellerCarts.clear();
      }
    } catch (error) {
      AppLoggerHelper.error('LoadCartItems error', error);
      EasyLoading.showError('Failed to load cart items');
      sellerCarts.clear();
    } finally {
      isLoading.value = false;
    }
  }

  bool canSelectItem(CartItem item) {
    if (selectedSellerId.value.isEmpty) {
      return true;
    }
    return item.sellerId == selectedSellerId.value;
  }

  void toggleItemSelection(String itemId, bool? value) {
    try {
      AppLoggerHelper.info('Toggling item selection for ID: $itemId');
      
      CartItem? targetItem;
      for (var sellerCart in sellerCarts) {
        final item = sellerCart.items.firstWhereOrNull(
          (item) => item.id == itemId,
        );
        if (item != null) {
          targetItem = item;
          break;
        }
      }

      if (targetItem == null) {
        AppLoggerHelper.error('Item not found for selection toggle: $itemId');
        return;
      }

      final newValue = value ?? false;

      if (newValue) {
        if (!canSelectItem(targetItem)) {
          EasyLoading.showInfo(
            'You can only select items from the same shop',
          );
          return;
        }

        targetItem.isSelected = true;
        if (selectedSellerId.value.isEmpty) {
          selectedSellerId.value = targetItem.sellerId;
        }
      } else {
        targetItem.isSelected = false;

        if (!cartItems.any((item) => item.isSelected)) {
          selectedSellerId.value = '';
        }
      }

      sellerCarts.refresh();
      AppLoggerHelper.info('Item selection toggled successfully');
    } catch (error) {
      AppLoggerHelper.error('Error toggling item selection for $itemId', error);
    }
  }

  void updateQuantity(String itemId, int newQuantity) {
    for (var sellerCart in sellerCarts) {
      final itemIndex = sellerCart.items.indexWhere(
        (item) => item.id == itemId,
      );
      if (itemIndex != -1 && newQuantity > 0) {
        sellerCart.items[itemIndex].quantity = newQuantity;
        sellerCarts.refresh();
        return;
      }
    }
  }

  void incrementQuantity(String itemId) {
    try {
      for (var sellerCart in sellerCarts) {
        final item = sellerCart.items.firstWhereOrNull(
          (item) => item.id == itemId,
        );
        if (item != null) {
          updateQuantity(itemId, item.quantity + 1);
          return;
        }
      }
      AppLoggerHelper.error('Item not found for increment: $itemId');
    } catch (error) {
      AppLoggerHelper.error(
        'Error incrementing quantity for item $itemId',
        error,
      );
    }
  }

  void decrementQuantity(String itemId) {
    try {
      for (var sellerCart in sellerCarts) {
        final item = sellerCart.items.firstWhereOrNull(
          (item) => item.id == itemId,
        );
        if (item != null) {
          if (item.quantity > 1) {
            updateQuantity(itemId, item.quantity - 1);
          }
          return;
        }
      }
      AppLoggerHelper.error('Item not found for decrement: $itemId');
    } catch (error) {
      AppLoggerHelper.error(
        'Error decrementing quantity for item $itemId',
        error,
      );
    }
  }

  void removeItem(String itemId) {
    for (var sellerCart in sellerCarts) {
      sellerCart.items.removeWhere((item) => item.id == itemId);
    }
    
    sellerCarts.removeWhere((seller) => seller.items.isEmpty);
    
    if (!cartItems.any((item) => item.isSelected)) {
      selectedSellerId.value = '';
    }
    
    sellerCarts.refresh();
  }

  double get subtotal {
    final total = cartItems
        .where((item) => item.isSelected)
        .fold(0.0, (sum, item) => sum + item.totalPrice);
    return double.parse(total.toStringAsFixed(2));
  }

  int get selectedItemsCount {
    return cartItems.where((item) => item.isSelected).length;
  }

  int get totalItemsCount => cartItems.length;

  List<CartItem> get selectedItems {
    return cartItems.where((item) => item.isSelected).toList();
  }
}
