import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';

class ExpandableSection extends StatelessWidget {
  final String title;
  final Widget? content;
  final RxBool isExpanded;

  const ExpandableSection({
    super.key,
    required this.title,
    this.content,
    required this.isExpanded,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => isExpanded.toggle(),
          child: Container(
            padding: EdgeInsets.symmetric(vertical: AppSizes.szH12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textColor,
                  ),
                ),
                Container(
                  width: AppSizes.szW40,
                  height: AppSizes.szH40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEFEFE),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 19.4,
                        offset: const Offset(5, 4),
                      ),
                    ],
                  ),
                  child: Obx(
                    () => Icon(
                      isExpanded.value
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: AppSizes.szR24,
                      color: const Color(0xFF0C4651),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Expandable content
        Obx(
          () => AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: isExpanded.value ? null : 0,
            child: isExpanded.value ? content : null,
          ),
        ),
      ],
    );
  }
}
