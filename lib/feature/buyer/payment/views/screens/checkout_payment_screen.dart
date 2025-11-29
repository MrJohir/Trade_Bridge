// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:hamdann71/core/common/common_widgets/common_button.dart';
// import 'package:hamdann71/core/common/style/textstyle.dart';
// import 'package:hamdann71/core/utils/app_colors.dart';
// import 'package:hamdann71/core/utils/sizer.dart';
// import 'package:hamdann71/feature/buyer/payment/controllers/checkout_payment_controller.dart';

// class CheckoutPaymentScreen extends StatelessWidget {
//   CheckoutPaymentScreen({super.key});

//   final CheckoutPaymentController controller =
//       Get.put(CheckoutPaymentController());

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: AppBar(
//         backgroundColor: AppColors.backgroundColor,
//         elevation: 0,
//         centerTitle: true,
//         title: Text(
//           'Checkout Payment',
//           style: getTextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.w600,
//             color: const Color(0xFF333333),
//           ),
//         ),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF333333)),
//           onPressed: () => Get.back(),
//         ),
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: EdgeInsets.symmetric(
//             horizontal: AppSizes.szW16,
//             vertical: AppSizes.szH16,
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildOrderInfoSection(),
//               SizedBox(height: 24.h),
//               _buildCardInputSection(),
//               SizedBox(height: 32.h),
//               Obx(
//                 () {
//                   final isProcessing = controller.isProcessing.value;
//                   return Opacity(
//                     opacity: isProcessing ? 0.6 : 1.0,
//                     child: CommonButton(
//                       text: isProcessing ? 'Processing...' : 'Pay',
//                       onTap: () {
//                         if (!isProcessing) {
//                           controller.submitPayment();
//                         }
//                       },
//                       color: AppColors.primaryColor,
//                       textcolor: AppColors.buttontext,
//                       height: 48.h,
//                     ),
//                   );
//                 },
//               ),
//               SizedBox(height: 16.h),
//               Obx(
//                 () {
//                   final isProcessing = controller.isProcessing.value;
//                   return Opacity(
//                     opacity: isProcessing ? 0.6 : 1.0,
//                     child: CommonButton(
//                       text: 'Cancel',
//                       onTap: () {
//                         if (!isProcessing) {
//                           Get.back();
//                         }
//                       },
//                       color: Colors.transparent,
//                       bordercolor: AppColors.buttontext,
//                       textcolor: AppColors.buttontext,
//                       height: 48.h,
//                     ),
//                   );
//                 },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildOrderInfoSection() {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.all(AppSizes.szW16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12.r),
//         border: Border.all(color: const Color(0xFFEBEBEB)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Order Summary',
//             style: getTextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.w600,
//               color: const Color(0xFF333333),
//             ),
//           ),
//           SizedBox(height: 12.h),
//           _buildSummaryRow('Order ID', controller.orderId),
//           SizedBox(height: 8.h),
//           _buildSummaryRow(
//             'Amount',
//             controller.amount > 0
//                 ? '${controller.amount.toStringAsFixed(2)} AED'
//                 : '-',
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSummaryRow(String label, String value) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           label,
//           style: getTextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w400,
//             color: const Color(0xFF565656),
//           ),
//         ),
//         Flexible(
//           child: Text(
//             value,
//             textAlign: TextAlign.right,
//             style: getTextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w500,
//               color: const Color(0xFF333333),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildCardInputSection() {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.all(AppSizes.szW16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12.r),
//         border: Border.all(color: const Color(0xFFEBEBEB)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Card Details',
//             style: getTextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.w600,
//               color: const Color(0xFF333333),
//             ),
//           ),
//           SizedBox(height: 16.h),
//           _buildInputField(
//             label: 'Card Number',
//             hintText: '0000 0000 0000 0000',
//             textController: controller.cardNumberController,
//             keyboardType: TextInputType.number,
//           ),
//           SizedBox(height: 16.h),
//           Row(
//             children: [
//               Expanded(
//                 child: _buildInputField(
//                   label: 'Expiry Month',
//                   hintText: 'MM',
//                   textController: controller.expiryMonthController,
//                   keyboardType: TextInputType.number,
//                 ),
//               ),
//               SizedBox(width: 12.w),
//               Expanded(
//                 child: _buildInputField(
//                   label: 'Expiry Year',
//                   hintText: 'YYYY',
//                   textController: controller.expiryYearController,
//                   keyboardType: TextInputType.number,
//                 ),
//               ),
//               SizedBox(width: 12.w),
//               Expanded(
//                 child: _buildInputField(
//                   label: 'CVV',
//                   hintText: '***',
//                   textController: controller.cvvController,
//                   keyboardType: TextInputType.number,
//                   obscureText: true,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildInputField({
//     required String label,
//     required String hintText,
//     required TextEditingController textController,
//     TextInputType keyboardType = TextInputType.text,
//     bool obscureText = false,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: getTextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w400,
//             color: const Color(0xFF565656),
//           ),
//         ),
//         SizedBox(height: 8.h),
//         Container(
//           decoration: BoxDecoration(
//             color: const Color(0xFFFAFAF6),
//             borderRadius: BorderRadius.circular(12.r),
//             border: Border.all(color: const Color(0xFFE2E1DC)),
//           ),
//           child: TextField(
//             controller: textController,
//             keyboardType: keyboardType,
//             obscureText: obscureText,
//             decoration: InputDecoration(
//               border: InputBorder.none,
//               hintText: hintText,
//               contentPadding: EdgeInsets.symmetric(
//                 horizontal: 16.w,
//                 vertical: 18.h,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
