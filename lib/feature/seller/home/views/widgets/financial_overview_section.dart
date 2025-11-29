import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/home/controllers/seller_home_controller.dart';

class FinancialOverviewSection extends StatelessWidget {
  const FinancialOverviewSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SellerHomeController>();

    return Container(
      padding: EdgeInsets.all(AppSizes.szW12),
      decoration: BoxDecoration(
        color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(AppSizes.szR16),
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// section title
          Text(
            'Financial Overview',
            style: getTextStyle(
              fontSize: AppSizes.font20,
              fontWeight: FontWeight.w500,
              color: AppColors.black56,
              height: 1.3,
            ),
          ),

          SizedBox(height: AppSizes.szH20),

          /// current balance and withdraw button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              /// current balance
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Current Balance',
                    style: getTextStyle(
                      fontSize: AppSizes.font12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF666666),
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: AppSizes.szH4),
                  Obx(
                    () => Text(
                      '${controller.currentBalance.value} AED',
                      style: getTextStyle(
                        fontSize: AppSizes.font20,
                        fontWeight: FontWeight.w500,
                        color: AppColors.darkTeal,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),

              /// withdraw button
              // GestureDetector(
              //   onTap: controller.onWithdrawPressed,
              //   child: Container(
              //     padding: EdgeInsets.symmetric(
              //       horizontal: AppSizes.szW40,
              //       vertical: AppSizes.szH10,
              //     ),
              //     decoration: BoxDecoration(
              //       color: AppColors.primaryColor,
              //       borderRadius: BorderRadius.circular(36.0),
              //     ),
              //     child: Text(
              //       'Withdraw',
              //       style: getTextStyle(
              //         fontSize: AppSizes.font16,
              //         fontWeight: FontWeight.w600,
              //         color: AppColors.darkTeal,
              //         height: 1.5,
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),

          SizedBox(height: AppSizes.szH20),

          /// pending and processing amounts
          Row(
            children: [
              /// pending
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSizes.szW16,
                    vertical: AppSizes.szH8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7EDEE),
                    borderRadius: BorderRadius.circular(AppSizes.szR12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Pending',
                        style: getTextStyle(
                          fontSize: AppSizes.font12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF666666),
                          height: 1.3,
                        ),
                      ),
                      SizedBox(height: AppSizes.szH4),
                      Obx(
                        () => Text(
                          '${controller.pendingAmount.value} AED',
                          style: getTextStyle(
                            fontSize: AppSizes.font16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textColor,
                            letterSpacing: -0.32,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(width: AppSizes.szW16),

              /// processing
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSizes.szW16,
                    vertical: AppSizes.szH8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7EDEE),
                    borderRadius: BorderRadius.circular(AppSizes.szR12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Processing',
                        style: getTextStyle(
                          fontSize: AppSizes.font12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF666666),
                          height: 1.3,
                        ),
                      ),
                      SizedBox(height: AppSizes.szH4),
                      Obx(
                        () => Text(
                          '${controller.processingAmount.value} AED',
                          style: getTextStyle(
                            fontSize: AppSizes.font16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textColor,
                            letterSpacing: -0.32,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
