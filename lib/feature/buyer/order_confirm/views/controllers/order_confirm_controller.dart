import 'package:get/get.dart';

class OrderConfirmController extends GetxController {
  static OrderConfirmController get instance =>
      Get.find<OrderConfirmController>();

  /// Order Details
  final RxString orderNumber = '#ORD-3457350375'.obs;
  final RxString paymentDate = '20 June, 2025'.obs;
  final RxString transactionId = '#98593656'.obs;
  final RxString customerName = 'John Doe'.obs;
  final RxString customerAddress =
      '123 Main St, Apt #4B\nNew York, NY 10001\nUnited States'.obs;
  final RxString shippingMethod = 'Standard Shipping (3-5 business days)'.obs;
  final RxString cardNumber = '1234'.obs;

  /// Order Items
  final RxList<OrderItem> orderItems = <OrderItem>[
    OrderItem(
      name: 'Wireless earbuds',
      imageUrl:
          'https://images.unsplash.com/photo-1572569511254-d8f925fe2cbb?w=400',
      quantity: 2,
      price: 100.0,
    ),
    OrderItem(
      name: 'Cotton T-shirt',
      imageUrl:
          'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=400',
      quantity: 1,
      price: 50.0,
    ),
    OrderItem(
      name: 'Homemade Cake',
      imageUrl:
          'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=400',
      quantity: 1,
      price: 130.0,
    ),
  ].obs;

  /// Price Calculations
  final RxDouble subtotal = 279.97.obs;
  final RxDouble shippingCost = 9.99.obs;
  final RxDouble tax = 18.70.obs;
  final RxDouble total = 308.66.obs;

  /// Navigation Methods
  void navigateToHome() {
    Get.offAllNamed('/bottomNavBarScreen');
  }

  void navigateToOrderStatus() {
    // Navigate to order status/tracking screen
    Get.toNamed('/order-status'); // Adjust route as needed
  }

  void goBack() {
    Get.back();
  }

  @override
  void onInit() {
    super.onInit();
    // Calculate totals if needed
    _calculateTotals();
  }

  void _calculateTotals() {
    double itemsTotal = orderItems.fold(
      0.0,
      (sum, item) => sum + (item.price * item.quantity),
    );
    subtotal.value = itemsTotal;
    total.value = subtotal.value + shippingCost.value + tax.value;
  }
}

class OrderItem {
  final String name;
  final String imageUrl;
  final int quantity;
  final double price;

  OrderItem({
    required this.name,
    required this.imageUrl,
    required this.quantity,
    required this.price,
  });
}
