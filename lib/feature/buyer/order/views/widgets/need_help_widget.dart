import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';

class NeedHelpWidget extends StatelessWidget {
  final VoidCallback? onContactSupport;

  const NeedHelpWidget({super.key, this.onContactSupport});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFE2E1DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Need Help?',
            style: getTextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF333333),
            ),
          ),
          SizedBox(height: 20.h),
          GestureDetector(
            onTap: onContactSupport,
            child: Container(
              width: double.infinity,
              height: 48.h,
              padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: const Color(0xFFE6FF2A),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.support_agent,
                    size: 24.r,
                    color: const Color(0xFF0C4651),
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    'Contact Support',
                    style: getTextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF0C4651),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
