import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/core/utils/image_path.dart';
import 'package:hamdann71/feature/seller/profile_section/profile/controllers/profile_controller.dart';

import '../../../../buyer/notification/views/screen/notification_screen.dart';
import '../../../../../core/common/controller/location_controller.dart';

class TopHeaderSection extends StatelessWidget {
  const TopHeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    final LocationController locationController = Get.put(LocationController());
    final ProfileController profileController = Get.put(ProfileController());

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        /// user avatar and location
        Row(
          children: [
            /// avatar image
            Container(
              width: AppSizes.szW40,
              height: AppSizes.szH40,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: Obx(
                  () => CachedNetworkImage(
                    imageUrl: profileController.userAvatar.value,
                    width: AppSizes.szW40,
                    height: AppSizes.szH40,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Image.asset(
                      ImagePath.profileAvatar,
                      width: AppSizes.szW40,
                      height: AppSizes.szH40,
                      fit: BoxFit.cover,
                    ),
                    errorWidget: (context, url, error) => Image.asset(
                      ImagePath.profileAvatar,
                      width: AppSizes.szW40,
                      height: AppSizes.szH40,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(width: AppSizes.szW8),

            /// location info
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Location',
                  style: getTextStyle(
                    fontSize: AppSizes.font12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.black56,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: AppSizes.szH2),
                Row(
                  children: [
                    Obx(() {
                      if (locationController.userLocation.isEmpty) {
                        return Text(
                          'Searching for your location',
                          style: getTextStyle(
                            fontSize: AppSizes.font14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textColor,
                            height: 1.3,
                          ),
                        );
                      }
                      return Text(
                        locationController.userLocation.value,
                        style: getTextStyle(
                          fontSize: AppSizes.font14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textColor,
                          height: 1.3,
                        ),
                      );
                    }),
                    SizedBox(width: AppSizes.szW4),
                    Icon(
                      Icons.location_on,
                      size: AppSizes.szH20,
                      color: AppColors.textColor,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),

        /// notification icon
        Container(
          width: AppSizes.szW40,
          height: AppSizes.szH40,
          decoration: BoxDecoration(
            color: AppColors.offWhite,
            borderRadius: BorderRadius.circular(AppSizes.szR8),
            border: Border.all(color: const Color(0xFFE2E1DC), width: 1),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                // handle notification tap
                Get.to(() => NotificationScreen());
              },
              borderRadius: BorderRadius.circular(AppSizes.szR8),
              child: Icon(
                Icons.notifications_none,
                size: AppSizes.szH24,
                color: AppColors.textColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
