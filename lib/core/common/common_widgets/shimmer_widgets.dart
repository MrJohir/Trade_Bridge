import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';

/// Reusable shimmer widgets used across the app.
class ProfileHeaderShimmer extends StatelessWidget {
  const ProfileHeaderShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final base = Colors.grey.shade300;
    final highlight = Colors.grey.shade100;

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Container(
        padding: EdgeInsets.all(AppSizes.szW12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppSizes.szR16),
        ),
        child: Row(
          children: [
            // circular avatar skeleton
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: AppSizes.szW40,
                height: AppSizes.szH40,
                color: base,
              ),
            ),

            SizedBox(width: AppSizes.szW8),

            // text lines
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: AppSizes.szH14,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: base,
                      borderRadius: BorderRadius.circular(AppSizes.szR8),
                    ),
                  ),
                  SizedBox(height: AppSizes.szH6),
                  Container(
                    height: AppSizes.szH12,
                    width: AppSizes.szW120,
                    decoration: BoxDecoration(
                      color: base,
                      borderRadius: BorderRadius.circular(AppSizes.szR8),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: AppSizes.szW8),

            // small icon placeholder
            Container(
              width: AppSizes.szW24,
              height: AppSizes.szH24,
              decoration: BoxDecoration(
                color: base,
                borderRadius: BorderRadius.circular(AppSizes.szR6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileInformationShimmer extends StatelessWidget {
  const ProfileInformationShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final base = Colors.grey.shade300;
    final highlight = Colors.grey.shade100;

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Container(
        padding: EdgeInsets.all(AppSizes.szW12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppSizes.szR12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // section title skeleton
            Container(
              height: AppSizes.szH18,
              width: AppSizes.szW120,
              decoration: BoxDecoration(
                color: base,
                borderRadius: BorderRadius.circular(AppSizes.szR8),
              ),
            ),

            SizedBox(height: AppSizes.szH16),

            // list of info rows (icon + label + value)
            Column(
              children: List.generate(
                4,
                (index) => Padding(
                  padding: EdgeInsets.only(bottom: AppSizes.szH12),
                  child: Row(
                    children: [
                      // icon placeholder
                      Container(
                        width: AppSizes.szW24,
                        height: AppSizes.szH24,
                        decoration: BoxDecoration(
                          color: base,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: AppSizes.szW8),
                      // label & value stacked
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: AppSizes.szH12,
                              width: AppSizes.szW100,
                              decoration: BoxDecoration(
                                color: base,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.szR8,
                                ),
                              ),
                            ),
                            SizedBox(height: AppSizes.szH4),
                            Container(
                              height: AppSizes.szH12,
                              decoration: BoxDecoration(
                                color: base,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.szR8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
