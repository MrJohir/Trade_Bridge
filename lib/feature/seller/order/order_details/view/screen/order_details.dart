import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/image_path.dart';
import 'package:hamdann71/feature/seller/order/order_details/controller/order_details_controller.dart';
import 'package:hamdann71/feature/seller/order/order_details/model/seller_order_details_model.dart';
import 'package:hamdann71/feature/seller/order/order_details/view/widgets/customar_info_card.dart';
import 'package:hamdann71/feature/seller/order/order_details/view/widgets/order_status_card.dart';
import 'package:hamdann71/feature/seller/order/order_details/view/widgets/order_summery.dart';
import 'package:hamdann71/feature/seller/order/order_details/view/widgets/orderdetails.dart';
import 'package:hamdann71/feature/seller/order/order_details/view/widgets/shimmer_details_order.dart';
import 'package:hamdann71/feature/seller/order/order_details/view/widgets/shipping_info.dart';
import 'package:hamdann71/feature/seller/order/order_return/views/screens/order_return_screen.dart';

class OrderDetails extends StatelessWidget {
  const OrderDetails({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return GetX<SellerOrderDetailsController>(
      init: SellerOrderDetailsController(orderId: orderId),
      builder: (controller) {
        final bool isLoading = controller.isLoading.value;
        final String error = controller.errorMessage.value;
        final SellerOrderDetailsModel? data = controller.order.value;

        return RefreshIndicator(
          onRefresh: controller.fetchOrderDetails,
          child: Scaffold(
            backgroundColor: AppColors.backgroundColor,
            body: Padding(
              padding: const EdgeInsets.only(
                left: 16.0,
                right: 16.0,
                top: 50.0,
              ),
              child: Column(
                children: [
                  CommonAppbar(title: 'Order Details', showBackButton: true),
                  14.verticalSpace,
                  Expanded(
                    child: Builder(
                      builder: (_) {
                        if (isLoading) {
                          return const Center(child: OrderDetailsShimmer());
                        }

                        if (error.isNotEmpty) {
                          return Center(
                            child: Text(
                              error,
                              style: getTextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.red2A,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          );
                        }

                        if (data == null) {
                          return Center(
                            child: Text(
                              'Order details not available.',
                              style: getTextStyle(fontSize: 14),
                            ),
                          );
                        }

                        final List<SellerOrderItem> items = data.items;
                        final List<String> itemNames = List.generate(
                          items.length,
                          (index) {
                            final SellerOrderItem item = items[index];
                            final String name = item.productName?.trim() ?? '';
                            if (name.isNotEmpty) {
                              return name;
                            }
                            final String productId = item.productId ?? '';
                            if (productId.isNotEmpty) {
                              return 'Product $productId';
                            }
                            return 'Item ${index + 1}';
                          },
                        );
                        final List<String> itemImages = items
                            .map((item) => item.image ?? ImagePath.onBoading1)
                            .toList();
                        final List<int> itemQuantities = items
                            .map((item) => item.quantity)
                            .toList();
                        final List<String> itemPrices = items
                            .map(
                              (item) =>
                                  '${data.currency.isNotEmpty ? data.currency : 'AED'} ${item.price.toStringAsFixed(2)}',
                            )
                            .toList();
                        final bool isUpdatingStatus =
                            controller.isUpdatingStatus.value;
                        final bool canMarkOutForDelivery =
                            controller.canMarkOutForDelivery;
                        final bool showOutForDeliveryButton =
                            canMarkOutForDelivery;
                        final bool showDeliveredButton =
                            !showOutForDeliveryButton &&
                            controller.canMarkDelivered;
                        final Color disabledBackground = AppColors.grayAF
                            .withValues(alpha: 0.3);
                        final Color disabledTextColor = AppColors.gray66;
                        final String normalizedStatus =
                            controller.order.value?.status.toLowerCase() ?? '';

                        return SingleChildScrollView(
                          child: Column(
                            children: [
                              20.verticalSpace,
                              // ✅ Show return card when return is requested or completed
                              if (normalizedStatus == 'return_requested' ||
                                  normalizedStatus == 'returned')
                                customerReturnCard(
                                  message:
                                      'The customer wishes to initiate a return for the purchased item.',
                                  onDetailsTap: () {
                                    Get.to(
                                      () => OrderReturnScreen(
                                        orderId: orderId,
                                        order: data,
                                      ),
                                    );
                                  },
                                ),
                              20.verticalSpace,
                              SellerOrderStatus(
                                status: data.status,
                                statusDates: data
                                    .statusDates, // or directly a Map if it’s already one
                                paymentStatus: data.paymentInfo?.paymentStatus,
                              ),
                              20.verticalSpace,
                              OrderDetailsCard(
                                title: 'Order Details',
                                itemNames: itemNames,
                                itemImages: itemImages,
                                itemQuantities: itemQuantities,
                                itemPrices: itemPrices,
                                subtotal:
                                    '${data.currency} ${data.subtotal.toStringAsFixed(2)}',
                                shipping:
                                    '${data.currency} ${data.shippingCost.toStringAsFixed(2)}',
                                tax:
                                    '${data.currency} ${data.tax.toStringAsFixed(2)}',
                                total:
                                    '${data.currency} ${data.totalAmount.toStringAsFixed(2)}',
                              ),
                              20.verticalSpace,
                              PaymentInfoCard(
                                title: 'Payment Information',
                                cardType: data.paymentMethod.isNotEmpty
                                    ? data.paymentMethod
                                    : 'Payment Method',
                                cardNumber:
                                    '**** **** **** ${data.paymentInfo?.cardLast4 ?? '----'}',
                                paymentStatus:
                                    (data.paymentInfo?.paymentStatus ??
                                            data.status)
                                        .capitalizeFirst!,
                                transactionId:
                                    data.paymentInfo?.transactionId ?? 'N/A',
                                paymentDate: _formatDate(
                                  data.paymentInfo?.paymentDate ??
                                      data.createdAt,
                                ),
                                totalPayment:
                                    '${data.currency} ${data.totalAmount.toStringAsFixed(2)}',
                                statusColor: _statusColor(
                                  data.paymentInfo?.paymentStatus ??
                                      data.status,
                                ),
                              ),
                              20.verticalSpace,
                              ShippingInfoCard(
                                recipientName:
                                    data.shippingAddress?.fullName ?? 'N/A',
                                address: _formatAddress(data.shippingAddress),
                                carrier: 'N/A',
                                trackingNumber: data.orderNumber,
                                estimatedDelivery: '--',
                              ),
                              20.verticalSpace,
                              CustomerInfoCard(
                                avatarUrl: '',
                                name: data.user?.name ?? 'Customer',
                                username: data.user?.email ?? 'N/A',
                                email: data.contactInfo?.email ?? 'N/A',
                                phone: data.contactInfo?.phone ?? 'N/A',
                                address: _formatAddress(data.shippingAddress),
                                customerSince: _formatDate(data.createdAt),
                                ordersCount: 'N/A',
                                totalSpends:
                                    '${data.currency} ${data.totalAmount.toStringAsFixed(2)}',
                              ),
                              20.verticalSpace,
                              Builder(
                                builder: (_) {
                                  Widget button;

                                  if (showOutForDeliveryButton) {
                                    button = CommonButton(
                                      icon: Icons.fire_truck_outlined,
                                      text: 'Mark Out for Delivery',
                                      onTap: () async {
                                        await controller.updateOrderStatus(
                                          'out_for_delivery',
                                        );
                                      },
                                    );
                                  } else if (showDeliveredButton) {
                                    button = CommonButton(
                                      icon: Icons.check_circle_outline,
                                      text: 'Mark as Delivered',
                                      onTap: () async {
                                        await controller.updateOrderStatus(
                                          'delivered',
                                        );
                                      },
                                    );
                                  } else {
                                    final String statusText = normalizedStatus
                                        .replaceAll('_', ' ');
                                    final String displayStatus =
                                        statusText.isNotEmpty
                                        ? statusText.capitalizeFirst!
                                        : 'Status';
                                    IconData statusIcon = Icons.info_outline;

                                    switch (normalizedStatus) {
                                      case 'delivered':
                                        statusIcon = Icons.check_circle;
                                        break;
                                      case 'cancelled':
                                        statusIcon = Icons.block;
                                        break;
                                      case 'returned':
                                        statusIcon = Icons.reply;
                                        break;
                                      case 'out_for_delivery':
                                        statusIcon =
                                            Icons.local_shipping_outlined;
                                        break;
                                    }

                                    button = AbsorbPointer(
                                      absorbing: true,
                                      child: CommonButton(
                                        icon: statusIcon,
                                        text: displayStatus,
                                        onTap: () {},
                                        color: disabledBackground,
                                        textcolor: disabledTextColor,
                                      ),
                                    );
                                  }

                                  return button;
                                },
                              ),
                              if (isUpdatingStatus) ...[
                                12.verticalSpace,
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 18.w,
                                      height: 18.w,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              AppColors.primaryColor,
                                            ),
                                      ),
                                    ),
                                    8.horizontalSpace,
                                    Text(
                                      'Updating status...',
                                      style: getTextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.gray66,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              20.verticalSpace,
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget customerReturnCard({
    required String message,
    VoidCallback? onDetailsTap,
  }) {
    return Container(
      width: 361.w,
      padding: const EdgeInsets.all(12),
      decoration: ShapeDecoration(
        color: const Color(0x19D9222A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 337.w,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: const Color(0xFFD9222A),
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: onDetailsTap,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Details',
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF192D4E),
                    decoration: TextDecoration.underline,
                    height: 1.3,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_forward,
                  size: 24,
                  color: Color(0xFF192D4E),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatAddress(ShippingAddress? address) {
    if (address == null) return 'N/A';
    final parts = [
      address.addressLine1,
      address.addressLine2,
      address.city,
      address.postalCode,
      address.country,
    ].where((part) => part != null && part.toString().trim().isNotEmpty);

    if (parts.isEmpty) return 'N/A';
    return parts.join(', ');
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '--';
    return '${date.day.toString().padLeft(2, '0')} '
        '${_monthName(date.month)}, ${date.year}';
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    if (month < 1 || month > 12) return '';
    return months[month - 1];
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'completed':
        return const Color(0xFF07AD36);
      case 'pending':
        return AppColors.orange00;
      case 'failed':
      case 'cancelled':
        return AppColors.red2A;
      default:
        return const Color(0xFF333333);
    }
  }
}
