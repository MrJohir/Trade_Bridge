// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/core/utils/svg-icon_helper.dart';
import 'package:hamdann71/core/common/common_widgets/shimmer_widgets.dart';
import 'package:hamdann71/feature/buyer/profile_screen/controllers/buyer_profile_controller.dart';
import 'package:hamdann71/feature/buyer/profile_screen/views/widgets/profile_info_card.dart';
import 'package:hamdann71/feature/buyer/profile_screen/views/widgets/profile_menu_tile.dart';

class ProfileScreenB extends StatelessWidget {
  const ProfileScreenB({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BuyerProfileController());

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Fixed App Bar
            Container(
              // padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
              child: _buildAppBar(),
            ),
            
            // Scrollable Content
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.loadUserProfile,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      children: [
                        SizedBox(height: 16.h),

                // Profile Info Card
                Obx(
                  () => controller.isLoading.value
                      ? const ProfileHeaderShimmer()
                      : ProfileInfoCard(
                          userName: controller.userName.value,
                          userEmail: controller.userEmail.value,
                          avatarUrl: controller.userAvatar.value,
                          onEditTap: controller.onEditProfile,
                        ),
                ),

                SizedBox(height: 24.h),

                // Profile Information Section
                _buildProfileInformationSection(controller),

                SizedBox(height: 30.h),

                // Wishlist
                ProfileMenuTile(
                  title: 'Wishlist',
                  trailing: Icon(Icons.chevron_right, size: 24.w),
                  onTap: controller.onWishlistTap,
                  textColor: AppColors.primaryText,
                ),

                SizedBox(height: 20.h),

                // Settings Section
                _buildSettingsSection(controller),

                SizedBox(height: 27.h),

                // Support & Help Section
                _buildSupportSection(controller),

                SizedBox(height: 38.h),

                // Logout
                ProfileMenuTile(
                  title: 'Log Out',
                  backgroundColor: AppColors.redErrorLight,
                  textColor: AppColors.redError,
                  trailing: SvgIconHelper.buildIcon(
                    assetPath: IconPath.exitIcon,
                    color: AppColors.redError,
                  ),
                  onTap: controller.logout,
                ),

                        SizedBox(height: 100.h), // Bottom navigation space
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Profile',
          style: getTextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryText,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileInformationSection(BuyerProfileController controller) {
    return Obx(
      () => controller.isLoading.value
          ? const ProfileInformationShimmer()
          : Container(
              width: 370.w,
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profile Information',
                    style: getTextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textColor,
                    ),
                  ),
                  SizedBox(height: 8.h),

                  Column(
                    children: [
                      ProfileDetailTile(
                        icon: IconPath.userIcon,
                        label: 'Full Name',
                        value: controller.userName.value,
                      ),
                      ProfileDetailTile(
                        icon: IconPath.mailIcon,
                        label: 'Email',
                        value: controller.userEmail.value,
                      ),
                      // ProfileDetailTile(
                      //   icon: IconPath.callIcon,
                      //   label: 'Phone Number',
                      //   value: controller.userPhone.value,
                      // ),
                      ProfileDetailTile(
                        icon: IconPath.locationIcon,
                        label: 'Shipping Address',
                        value: controller.shippingAddress.value,
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSettingsSection(BuyerProfileController controller) {
    return Container(
      width: 370.w,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settings',
            style: getTextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: AppColors.textColor,
            ),
          ),
          SizedBox(height: 10.h),

          // Payment Method
          // ProfileMenuTile(
          //   icon: IconPath.cardWalletIcon,
          //   title: 'Payment Method',
          //   backgroundColor: Colors.transparent,
          //   trailing: SvgIconHelper.buildIcon(
          //     assetPath: IconPath.rightArrowIcon,
          //   ),
          //   onTap: controller.onPaymentMethodTap,
          // ),

          // SizedBox(height: 20.h),

          // Notification with Toggle
          // ProfileMenuTile(
          //   icon: IconPath.notifyIcon,
          //   title: 'Notification',
          //   backgroundColor: Colors.transparent,
          //   trailing: Obx(
          //     () => SizedBox(
          //       width: 72.w,
          //       height: 30.h,
          //       child: Switch(
          //         value: controller.notificationsEnabled.value,
          //         onChanged: controller.toggleNotifications,
          //         activeThumbColor: AppColors.primaryColor,
          //         activeTrackColor: AppColors.profileAccent,
          //         inactiveThumbColor: Colors.white,
          //         inactiveTrackColor: AppColors.greyText.withValues(alpha: 0.3),
          //       ),
          //     ),
          //   ),
          //   onTap: null,
          // ),

          // SizedBox(height: 20.h),

          // Password
          ProfileMenuTile(
            icon: IconPath.securityIcon,
            title: 'Password',
            backgroundColor: Colors.transparent,
            trailing: SvgIconHelper.buildIcon(
              assetPath: IconPath.rightArrowIcon,
            ),
            onTap: controller.onPasswordTap,
          ),

          // SizedBox(height: 20.h),

          // Language
          // ProfileMenuTile(
          //   icon: IconPath.globalIcon,
          //   title: 'Language',
          //   backgroundColor: Colors.transparent,
          //   trailing: Row(
          //     mainAxisSize: MainAxisSize.min,
          //     children: [
          //       Obx(
          //         () => Text(
          //           controller.selectedLanguage.value,
          //           style: getTextStyle(
          //             fontSize: 14,
          //             fontWeight: FontWeight.w400,
          //             color: AppColors.subtitle89,
          //           ),
          //         ),
          //       ),
          //       SizedBox(width: 10.w),
          //       SvgIconHelper.buildIcon(assetPath: IconPath.rightArrowIcon),
          //     ],
          //   ),
          //   onTap: controller.onLanguageTap,
          // ),
        ],
      ),
    );
  }

  Widget _buildSupportSection(BuyerProfileController controller) {
    return Container(
      width: 370.w,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Support & Help',
            style: getTextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: AppColors.textColor,
            ),
          ),
          SizedBox(height: 14.h),

          // Contact & Support
          ProfileMenuTile(
            icon: IconPath.supportIcon,
            title: 'Contact & Support',
            backgroundColor: Colors.transparent,
            trailing: SvgIconHelper.buildIcon(
              assetPath: IconPath.rightArrowIcon,
            ),
            onTap: controller.onContactSupportTap,
          ),

          // SizedBox(height: 20.h),

          // // Rate App
          // ProfileMenuTile(
          //   icon: IconPath.starIcon,
          //   title: 'Rate App',
          //   backgroundColor: Colors.transparent,
          //   trailing: SvgIconHelper.buildIcon(
          //     assetPath: IconPath.rightArrowIcon,
          //   ),
          //   onTap: controller.onRateAppTap,
          // ),
        ],
      ),
    );
  }
}

class ProfileDetailTile extends StatelessWidget {
  final String icon;
  final String label;
  final String value;

  const ProfileDetailTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 24.w,
            height: 24.h,
            alignment: Alignment.center,
            child: SvgIconHelper.buildIcon(assetPath: icon),
          ),
          SizedBox(width: 8.w),

          // Label and value
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.black56,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: getTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.subtitle89,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
