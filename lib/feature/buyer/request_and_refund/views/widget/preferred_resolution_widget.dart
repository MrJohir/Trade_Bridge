import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:easy_radio/easy_radio.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/feature/buyer/request_and_refund/controller/request_refund_controller.dart';

class PreferredResolutionWidget extends StatelessWidget {
  const PreferredResolutionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = RequestRefundController.instance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        Text(
          'Preferred resolution',
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1A1A1A), // Jet Black
          ),
        ),

        SizedBox(height: 16.h),

        // Radio options (derived from controller to avoid mismatches)
        Obx(() {
          return Column(
            children: List.generate(controller.resolutionOptions.length, (
              index,
            ) {
              final value = controller.resolutionOptions[index];
              // Friendly title: show 'Return' label but send 'Refund Amount' value
              final title = value == 'Refund Amount' ? 'Return' : value;
              return Column(
                children: [
                  _buildRadioOption(
                    controller: controller,
                    value: value,
                    title: title,
                    subtitle: null,
                    isSelected: controller.preferredResolution.value == value,
                  ),
                  if (index < controller.resolutionOptions.length - 1)
                    SizedBox(height: 16.h),
                ],
              );
            }),
          );
        }),
      ],
    );
  }

  Widget _buildRadioOption({
    required RequestRefundController controller,
    required String value,
    required String title,
    String? subtitle,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => controller.setPreferredResolution(value),
      child: Container(
        height: 77.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          color: const Color(
            0xFFE5E5E5,
          ), // Foundation /Ghost White/ghost white-600
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            // Custom radio button using EasyRadio
            EasyRadio<String>(
              value: value,
              groupValue: controller.preferredResolution.value.isEmpty
                  ? null
                  : controller.preferredResolution.value,
              onChanged: (selectedValue) {
                if (selectedValue != null) {
                  controller.setPreferredResolution(selectedValue);
                }
              },
              dotColor: const Color(0xFF0C4651), // Dark teal
              dotRadius: 6.r,
              radius: 11.r,
            ),

            SizedBox(width: 12.w),

            // Text content
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF1A1A1A), // Jet Black
                  ),
                  children: [
                    TextSpan(text: title),
                    if (subtitle != null) ...[
                      const TextSpan(text: ' '),
                      TextSpan(
                        text: subtitle,
                        style: getTextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: const Color(
                            0xFF666666,
                          ), // Foundation /Jet Black/jet black-300
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
