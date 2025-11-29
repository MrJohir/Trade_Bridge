import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/feature/seller/order/order_details/model/seller_order_details_model.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

class SellerOrderDetailsController extends GetxController {
  SellerOrderDetailsController({required this.orderId});

  final String orderId;
  final NetworkCaller _networkCaller = NetworkCaller();

  final RxBool isLoading = false.obs;
  final RxBool isUpdatingStatus = false.obs;
  final RxString errorMessage = ''.obs;
  final Rxn<SellerOrderDetailsModel> order = Rxn<SellerOrderDetailsModel>();

  @override
  void onInit() {
    super.onInit();
    fetchOrderDetails();
  }

  Future<void> fetchOrderDetails() async {
    isLoading.value = true;
    errorMessage.value = '';

    final response = await _networkCaller.getRequest(
      ApiConstant.orderDetailsUrl(orderId),
    );

    if (response.isSuccess && response.responseData is Map) {
      try {
        final Map<String, dynamic> dataMap = Map<String, dynamic>.from(
          response.responseData as Map,
        );
        final dynamic data = dataMap['data'];

        if (data is Map<String, dynamic>) {
          order.value = SellerOrderDetailsModel.fromJson(data);
        } else {
          order.value = null;
          errorMessage.value = 'Invalid order response';
        }
      } catch (_) {
        order.value = null;
        errorMessage.value = 'Failed to parse order details';
      }
    } else {
      order.value = null;
      errorMessage.value = response.errorMessage.isNotEmpty
          ? response.errorMessage
          : 'Failed to load order details';
    }

    isLoading.value = false;
  }

  bool get _hasOrder => order.value != null;

  String get _normalizedStatus =>
      order.value?.status.toLowerCase() ?? '';

  bool get canMarkOutForDelivery {
    if (isUpdatingStatus.value) return false;
    if (!_hasOrder) return false;
    final status = _normalizedStatus;
    return status != 'out_for_delivery' &&
        status != 'delivered' &&
        status != 'cancelled' &&
        status != 'returned';
  }

  bool get canMarkDelivered {
    if (isUpdatingStatus.value) return false;
    if (!_hasOrder) return false;
    final status = _normalizedStatus;
    if (status == 'cancelled' || status == 'returned') return false;
    return status != 'delivered';
  }

  Future<void> updateOrderStatus(String status) async {
    if (!_hasOrder || isUpdatingStatus.value) return;

    isUpdatingStatus.value = true;
    
    // Show loading dialog with LoadingAnimationWidget
    Get.dialog(
      PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: EdgeInsets.all(20.r),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LoadingAnimationWidget.stretchedDots(
                  color: AppColors.primaryColor,
                  size: 50.w,
                ),
                SizedBox(height: 16.h),
                Text(
                  'Updating order status...',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF192D4E),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );

    try {
      final response = await _networkCaller.putRequest(
        ApiConstant.cancelOrderUrl(orderId),
        body: {
          'currency': order.value?.currency ?? 'AED',
          'status': status,
        },
      );

      // Dismiss loading dialog
      Get.back();

      if (response.isSuccess) {
        final formattedStatus =
            status.replaceAll('_', ' ').capitalizeFirst ?? status;
        
        // Show success dialog
        Get.dialog(
          Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80.w,
                    height: 80.w,
                    decoration: const BoxDecoration(
                      color: Color(0xFF07AD36),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 48.sp,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    'Success',
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF192D4E),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'Order marked as $formattedStatus',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF666666),
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 28.h),
                  SizedBox(
                    width: double.infinity,
                    height: 48.h,
                    child: ElevatedButton(
                      onPressed: () => Get.back(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFCDFF05),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'OK',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF192D4E),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        
        await fetchOrderDetails();
      } else {
        final message = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to update order status';
        
        // Show error dialog
        Get.dialog(
          Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80.w,
                    height: 80.w,
                    decoration: const BoxDecoration(
                      color: Color(0xFFD9222A),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 48.sp,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    'Error',
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF192D4E),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF666666),
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 28.h),
                  SizedBox(
                    width: double.infinity,
                    height: 48.h,
                    child: ElevatedButton(
                      onPressed: () => Get.back(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD9222A),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'OK',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    } catch (error) {
      // Dismiss loading dialog
      Get.back();
      
      // Show error dialog
      Get.dialog(
        Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80.w,
                  height: 80.w,
                  decoration: const BoxDecoration(
                    color: Color(0xFFD9222A),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 48.sp,
                  ),
                ),
                SizedBox(height: 24.h),
                Text(
                  'Error',
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF192D4E),
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  'Something went wrong. Please try again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF666666),
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 28.h),
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD9222A),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      'OK',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } finally {
      isUpdatingStatus.value = false;
    }
  }
}
