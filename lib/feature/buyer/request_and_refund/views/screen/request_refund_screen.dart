import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/feature/buyer/order/model/buyer_order_details_model.dart';
import 'package:hamdann71/feature/buyer/request_and_refund/controller/request_refund_controller.dart';
import 'package:hamdann71/feature/buyer/request_and_refund/views/widget/request_refund_text_field.dart';
import 'package:hamdann71/feature/buyer/request_and_refund/views/widget/add_photo_widget.dart';
import 'package:hamdann71/feature/buyer/request_and_refund/views/widget/preferred_resolution_widget.dart';

class RequestRefundScreen extends StatelessWidget {
  const RequestRefundScreen({
    super.key,
    required this.orderDetails,
    required this.orderId,
  });
  final BuyerOrderDetailsModel orderDetails;
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(RequestRefundController());

    // Initialize controller with order data
    controller.initializeOrderData(
      orderIdValue: orderId,
      productIdValue: orderDetails.items.isNotEmpty
          ? orderDetails.items.first.productId.id
          : null,
      productNameValue: orderDetails.items.isNotEmpty
          ? orderDetails.items.first.productId.name
          : null,
      productImageValue: orderDetails.items.isNotEmpty
          ? orderDetails.items.first.image
          : null,
      productPriceValue: orderDetails.items.isNotEmpty
          ? orderDetails.totalAmount
          : null,
      productQuantityValue: orderDetails.items.isNotEmpty
          ? orderDetails.items.length
          : null,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F2),
      appBar: AppBar(
        title: _buildAppBar(controller),
        automaticallyImplyLeading: false,
      ), // Off white background
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Scrollable content
              Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: const Color(
                    0xFFFFF7EC,
                  ), // Foundation /Goldennrod/goldennrod-50
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: const Color(
                      0xFFE5E5E5,
                    ), // Foundation /Ghost White/ghost white-600
                    width: 1,
                  ),
                ),
                child: Form(
                  key: controller.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order Details Section
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(16.r),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: const Color(0xFFE5E5E5),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header with Order Details title and Order ID
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Order Details',
                                  style: getTextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1A1A1A),
                                  ),
                                ),
                                Text(
                                  orderDetails.orderNumber.isNotEmpty ? orderDetails.orderNumber : orderId,
                                  style: getTextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF666666),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            
                            // Product Items List
                            ...orderDetails.items.asMap().entries.map((entry) {
                              final item = entry.value;
                              final isLast = entry.key == orderDetails.items.length - 1;
                              
                              return Column(
                                children: [
                                  Row(
                                    children: [
                                      // Product Image
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8.r),
                                        child: Image.network(
                                          item.image,
                                          width: 40.w,
                                          height: 40.w,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              width: 40.w,
                                              height: 40.w,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFD9D9D9),
                                                borderRadius: BorderRadius.circular(8.r),
                                              ),
                                              child: Icon(
                                                Icons.image,
                                                color: Colors.grey[600],
                                                size: 20.sp,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      
                                      // Product Name and Quantity
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.productId.name,
                                              style: getTextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                                color: const Color(0xFF1A1A1A),
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            SizedBox(height: 2.h),
                                            Text(
                                              'Qty ${item.quantity}',
                                              style: getTextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w400,
                                                color: const Color(0xFF666666),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      
                                      // Price
                                      Text(
                                        '${orderDetails.currency} ${item.price.toStringAsFixed(2)}',
                                        style: getTextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF1A1A1A),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (!isLast) SizedBox(height: 12.h),
                                ],
                              );
                            }),
                            
                            SizedBox(height: 16.h),
                            Divider(color: const Color(0xFFE5E5E5), height: 1),
                            SizedBox(height: 12.h),
                            
                            // Subtotal
                            _buildPriceRow(
                              'Subtotal',
                              '${orderDetails.currency} ${orderDetails.subtotal.toStringAsFixed(2)}',
                            ),
                            SizedBox(height: 8.h),
                            
                            // Shipping
                            _buildPriceRow(
                              'Shipping (standard)',
                              '${orderDetails.currency} ${orderDetails.shippingCost.toStringAsFixed(2)}',
                            ),
                            SizedBox(height: 8.h),
                            
                            // Tax
                            _buildPriceRow(
                              'Tax',
                              '${orderDetails.currency} ${orderDetails.tax.toStringAsFixed(2)}',
                            ),
                            SizedBox(height: 12.h),
                            Divider(color: const Color(0xFFE5E5E5), height: 1),
                            SizedBox(height: 12.h),
                            
                            // Total
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total',
                                  style: getTextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1A1A1A),
                                  ),
                                ),
                                Text(
                                  '${orderDetails.currency} ${orderDetails.totalAmount.toStringAsFixed(2)}',
                                  style: getTextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1A1A1A),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20.h),

                      // Form content
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Reason for refund dropdown
                          RequestRefundDropdownField(
                            label: 'Reason for refund',
                            hintText: 'Select a reason',
                            value: controller.selectedReason.value.isEmpty
                                ? null
                                : controller.selectedReason.value,
                            items: controller.refundReasons,
                            onChanged: (value) {
                              if (value != null) {
                                controller.setSelectedReason(value);
                              }
                            },
                            validator: controller.validateReason,
                          ),

                          SizedBox(height: 20.h),

                          // Describe the issue
                          RequestRefundTextField(
                            label: 'Describe the issue',
                            controller: controller.descriptionController,
                            validator: controller.validateDescription,
                            maxLines: 5,
                            keyboardType: TextInputType.multiline,
                          ),

                          SizedBox(height: 32.h),

                          // Upload image section
                          const AddPhotoWidget(),

                          SizedBox(height: 32.h),

                          // Preferred resolution section
                          const PreferredResolutionWidget(),

                          SizedBox(height: 32.h),

                          // Submit button
                          Obx(() {
                            return CommonButton(
                              text: 'Submit Request',
                              onTap: controller.isLoading.value
                                  ? () {}
                                  : controller.submitRefundRequest,
                              color: const Color(0xFF0C4651), // Dark teal
                              textcolor: const Color(
                                0xFFFEECEB,
                              ), // Foundation /Sunset Orenge/sunset orenge-50
                              height: 48.h,
                            );
                          }),

                          SizedBox(height: 32.h),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(RequestRefundController controller) {
    return Row(
      children: [
        // Back button
        GestureDetector(
          onTap: () {
            controller.navigateBack();
          },
          child: Container(
            width: 40.w,
            height: 40.h,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 19.4,
                  offset: Offset(5, 4),
                ),
              ],
            ),
            child: Icon(Icons.arrow_back, size: 24.w, color: Colors.black),
          ),
        ),

        Expanded(
          child: Center(
            child: Text(
              'Request Refund',
              style: getTextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1A1A1A), // Jet Black
              ),
            ),
          ),
        ),

        SizedBox(width: 48.w), // Balance the back button
      ],
    );
  }

  Widget _buildPriceRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF666666),
          ),
        ),
        Text(
          value,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1A1A1A),
          ),
        ),
      ],
    );
  }
}

