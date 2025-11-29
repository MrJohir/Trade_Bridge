// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:hamdann71/core/common/common_widgets/common_button.dart';
// import 'package:hamdann71/core/common/common_widgets/common_text_feild.dart';
// import 'package:hamdann71/core/common/style/textstyle.dart';
// import 'package:hamdann71/core/utils/app_colors.dart';
// import 'package:hamdann71/feature/seller/pricing_plan/choose_plan/models/pricing_plan_model.dart';
// import 'package:hamdann71/feature/seller/pricing_plan/payment_confirm/controllers/payment_confirm_controller.dart';

// class PaymentInfoScreen extends StatefulWidget {
//   const PaymentInfoScreen({super.key, required this.plan, this.isYearly = false});

//   final PricingPlanModel plan;
//   final bool isYearly;

//   @override
//   State<PaymentInfoScreen> createState() => _PaymentInfoScreenState();
// }

// class _PaymentInfoScreenState extends State<PaymentInfoScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _cardNumberController = TextEditingController();
//   final _expiryMonthController = TextEditingController();
//   final _expiryYearController = TextEditingController();
//   final _cvvController = TextEditingController();

//   late PaymentConfirmController controller;

//   @override
//   void initState() {
//     super.initState();
//     controller = PaymentConfirmController(widget.plan);
//   }

//   @override
//   void dispose() {
//     _cardNumberController.dispose();
//     _expiryMonthController.dispose();
//     _expiryYearController.dispose();
//     _cvvController.dispose();
//     super.dispose();
//   }

//   String? _validateCardNumber(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Card number is required';
//     }
//     if (value.replaceAll(' ', '').length != 16) {
//       return 'Card number must be 16 digits';
//     }
//     return null;
//   }

//   String? _validateExpiryMonth(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Month is required';
//     }
//     final month = int.tryParse(value);
//     if (month == null || month < 1 || month > 12) {
//       return 'Enter valid month (1-12)';
//     }
//     return null;
//   }

//   String? _validateExpiryYear(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Year is required';
//     }
//     // final year = int.tryParse(value);
//     // final currentYear = DateTime.now().year;
//     // if (year == null || year <= currentYear) {
//     //   return 'Year must be greater than $currentYear';
//     // }
//     return null;
//   }

//   String? _validateCVV(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'CVV is required';
//     }
//     if (value.length != 3) {
//       return 'CVV must be 3 digits';
//     }
//     return null;
//   }



//   @override
//   Widget build(BuildContext context) {
//     final price = widget.plan.getFormattedPriceForType(widget.isYearly);
    
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Payment Information',
//           style: getTextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.w600,
//             color: AppColors.primaryText,
//           ),
//         ),
//         backgroundColor: AppColors.offWhite,
//         elevation: 0,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back, color: AppColors.primaryText),
//           onPressed: () => Get.back(),
//         ),
//       ),
//       backgroundColor: AppColors.backgroundColor,
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(20.w),
//         child: Form(
//           key: _formKey,
//           autovalidateMode: AutovalidateMode.onUserInteraction,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Plan Summary
//               Align(
//                 alignment: Alignment.center,
//                 child: Container(
//                   padding: EdgeInsets.all(16.w),
//                   decoration: BoxDecoration(
//                     color: AppColors.primaryColor.withValues(alpha: 0.1),
//                     borderRadius: BorderRadius.circular(12.r),
//                     border: Border.all(color: AppColors.primaryColor.withValues(alpha: 0.2)),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Selected Plan',
//                         style: getTextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w500,
//                           color: AppColors.gray66,
//                         ),
//                       ),
//                       8.verticalSpace,
//                       Text(
//                         widget.plan.title,
//                         style: getTextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.primaryText,
//                         ),
//                       ),
//                       4.verticalSpace,
//                       Text(
//                         price,
//                         style: getTextStyle(
//                           fontSize: 24,
//                           fontWeight: FontWeight.w700,
//                           color: Colors.black,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
              
//               32.verticalSpace,
              
//               // Payment Form
//               Text(
//                 'Card Information',
//                 style: getTextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.primaryText,
//                 ),
//               ),
              
//               16.verticalSpace,
              
//               // Card Number
//               Text(
//                 'Card Number',
//                 style: getTextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w500,
//                   color: AppColors.labelTextColor,
//                 ),
//               ),
//               8.verticalSpace,
//               CommonTextFeild(
//                 controller: _cardNumberController,
//                 hintText: '1234 5678 9012 3456',
//                 keyboardType: TextInputType.number,
//                 validator: _validateCardNumber,
//                 prefixIcon: Icon(
//                   Icons.credit_card,
//                   color: AppColors.gray66,
//                 ),
//               ),
              
//               16.verticalSpace,
              
//               // Expiry Date Row
//               Row(
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Expiry Month',
//                           style: getTextStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w500,
//                             color: AppColors.labelTextColor,
//                           ),
//                         ),
//                         8.verticalSpace,
//                         CommonTextFeild(
//                           controller: _expiryMonthController,
//                           hintText: 'MM',
//                           keyboardType: TextInputType.number,
//                           validator: _validateExpiryMonth,
//                         ),
//                       ],
//                     ),
//                   ),
//                   16.horizontalSpace,
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Expiry Year',
//                           style: getTextStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w500,
//                             color: AppColors.labelTextColor,
//                           ),
//                         ),
//                         8.verticalSpace,
//                         CommonTextFeild(
//                           controller: _expiryYearController,
//                           hintText: 'YYYY',
//                           keyboardType: TextInputType.number,
//                           validator: _validateExpiryYear,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
              
//               16.verticalSpace,
              
//               // CVV
//               Text(
//                 'CVV',
//                 style: getTextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w500,
//                   color: AppColors.labelTextColor,
//                 ),
//               ),
//               8.verticalSpace,
//               CommonTextFeild(
//                 obscureText: true,
//                 controller: _cvvController,
//                 hintText: '123',
//                 keyboardType: TextInputType.number,
//                 validator: _validateCVV,
//                 prefixIcon: Icon(
//                   Icons.lock_outline,
//                   color: AppColors.gray66,
//                 ),
//               ),
              
//               40.verticalSpace,
              
//               // Payment Button
//               Obx(() => CommonButton(
//                 text: controller.isProcessing.value 
//                     ? 'Processing...' 
//                     : 'Pay $price',
//                 onTap: controller.isProcessing.value 
//                     ? () {} 
//                     : () {
//                         if (_formKey.currentState!.validate()) {
//                           controller.proceedToPayment(
//                             cardNumber: _cardNumberController.text,
//                             expiryMonth: _expiryMonthController.text,
//                             expiryYear: _expiryYearController.text,
//                             cvv: _cvvController.text,
//                           );
//                         }
//                       },
//                 color: controller.isProcessing.value 
//                     ? AppColors.primaryColor.withValues(alpha: 0.6)
//                     : AppColors.primaryColor,
//               )),
              
//               // 16.verticalSpace,
              
//               // // Security Note
//               // Container(
//               //   padding: EdgeInsets.all(12.w),
//               //   decoration: BoxDecoration(
//               //     color: Colors.green.withValues(alpha: 0.1),
//               //     borderRadius: BorderRadius.circular(8.r),
//               //     border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
//               //   ),
//               //   child: Row(
//               //     children: [
//               //       Icon(
//               //         Icons.security,
//               //         color: Colors.green,
//               //         size: 16.w,
//               //       ),
//               //       8.horizontalSpace,
//               //       Expanded(
//               //         child: Text(
//               //           'Your payment information is secure and encrypted',
//               //           style: getTextStyle(
//               //             fontSize: 12,
//               //             fontWeight: FontWeight.w400,
//               //             color: Colors.green.shade700,
//               //           ),
//               //         ),
//               //       ),
//               //     ],
//               //   ),
//               // ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }