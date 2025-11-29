import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/shimmer_widgets.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/core/utils/image_path.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/profile_section/profile/controllers/profile_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/profile/views/widgets/profile_info_card.dart';
import 'package:hamdann71/feature/seller/profile_section/profile/views/widgets/profile_menu_item.dart';
import 'package:hamdann71/feature/seller/profile_section/subscription_plan/controllers/subscription_plan_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = Get.put(ProfileController());

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.szW16),
          child: Column(
            children: [
              // app bar
              const CommonAppbar(title: 'Profile'),

              SizedBox(height: AppSizes.szH24),

              // scrollable content
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.loadUserProfile,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        // profile header card or shimmer
                        Obx(
                          () => controller.isLoading.value
                              ? const ProfileHeaderShimmer()
                              : _buildProfileHeader(controller),
                        ),

                        SizedBox(height: AppSizes.szH20),

                        // profile information section or shimmer
                        Obx(
                          () => controller.isLoading.value
                              ? const ProfileInformationShimmer()
                              : _buildProfileInformation(controller),
                        ),

                        SizedBox(height: AppSizes.szH20),

                        // store information
                        _buildStoreInformation(controller),

                        SizedBox(height: AppSizes.szH20),

                        // analytics & earnings
                        Visibility(
                          replacement: SizedBox.shrink(),
                          visible: StorageService.subscriptionPlan == 'advance' ||
                              StorageService.subscriptionPlan == 'advanceYearly',
                          child: _buildAnalyticsEarnings(controller),
                        ),

                        // SizedBox(height: AppSizes.szH20),
                             Visibility(
                          replacement: SizedBox.shrink(),
                          visible: StorageService.subscriptionPlan == 'advance' ||
                              StorageService.subscriptionPlan == 'advanceYearly',
                          child: SizedBox(height: AppSizes.szH20),
                        ),

                        // promotions
                        _buildPromotions(controller),

                        SizedBox(height: AppSizes.szH20),

                        // settings section
                        _buildSettings(controller),

                        SizedBox(height: AppSizes.szH20),

                        // subscription plan
                        _buildSubscriptionPlan(controller),

                        SizedBox(height: AppSizes.szH20),

                        // support & help section
                        _buildSupportHelp(controller),

                        SizedBox(height: AppSizes.szH40),

                        // logout button
                        _buildLogoutButton(controller),

                        SizedBox(height: AppSizes.szH40),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(ProfileController controller) {
    return Container(
      padding: EdgeInsets.all(AppSizes.szW12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.szR16),
      ),
      child: Row(
        children: [
          // profile image
          Container(
            width: AppSizes.szW40,
            height: AppSizes.szH40,
            decoration: const BoxDecoration(shape: BoxShape.circle),
            child: ClipOval(
              child: Obx(
                () => CachedNetworkImage(
                  imageUrl: controller.userAvatar.value,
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

          // name and email
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(
                  () => Text(
                    controller.userName.value,
                    style: getTextStyle(
                      fontSize: AppSizes.font16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textColor,
                      letterSpacing: -0.32,
                      height: 1.3,
                    ),
                  ),
                ),

                Obx(
                  () => Text(
                    controller.userEmail.value,
                    style: getTextStyle(
                      fontSize: AppSizes.font12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.profileTextEmail,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // edit icon
          InkWell(
            onTap: controller.editProfile,
            borderRadius: BorderRadius.circular(AppSizes.szR12),
            child: Padding(
              padding: EdgeInsets.all(AppSizes.szW4),
              child: SvgPicture.asset(
                IconPath.profileEdit,
                width: AppSizes.szW24,
                height: AppSizes.szH24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileInformation(ProfileController controller) {
    return Container(
      padding: EdgeInsets.all(AppSizes.szW12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profile Information',
            style: getTextStyle(
              fontSize: AppSizes.font20,
              fontWeight: FontWeight.w500,
              color: AppColors.textColor,
              height: 1.3,
            ),
          ),

          SizedBox(height: AppSizes.szH16),

          Column(
            children: [
              Obx(
                () => ProfileInfoCard(
                  iconPath: IconPath.profileUser,
                  label: 'Full Name',
                  value: controller.userName.value,
                ),
              ),

              SizedBox(height: AppSizes.szH12),

              Obx(
                () => ProfileInfoCard(
                  iconPath: IconPath.profileMail,
                  label: 'Email',
                  value: controller.userEmail.value,
                ),
              ),

              // SizedBox(height: AppSizes.szH12),

              // Obx(
              //   () => ProfileInfoCard(
              //     iconPath: IconPath.profileCall,
              //     label: 'Phone Number',
              //     value: controller.userPhone.value,
              //   ),
              // ),
              SizedBox(height: AppSizes.szH12),

              Obx(
                () => ProfileInfoCard(
                  iconPath: IconPath.profileLocation,
                  label: 'Address',
                  value: controller.userAddress.value,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStoreInformation(ProfileController controller) {
    return Container(
      padding: EdgeInsets.all(AppSizes.szW12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
      ),
      child: InkWell(
        onTap: controller.navigateToStoreInformation,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
        child: Row(
          children: [
            Text(
              'Store Information',
              style: getTextStyle(
                fontSize: AppSizes.font20,
                fontWeight: FontWeight.w500,
                color: AppColors.textColor,
                height: 1.3,
              ),
            ),

            const Spacer(),

            SizedBox(width: AppSizes.szW8),

            SvgPicture.asset(
              IconPath.profileArrowRight,
              width: AppSizes.szW24,
              height: AppSizes.szH24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsEarnings(ProfileController controller) {
    return Container(
      padding: EdgeInsets.all(AppSizes.szW12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
      ),
      child: InkWell(
        onTap: controller.navigateToAnalyticsEarnings,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
        child: Row(
          children: [
            Text(
              'Analytics & Earnings',
              style: getTextStyle(
                fontSize: AppSizes.font20,
                fontWeight: FontWeight.w500,
                color: AppColors.textColor,
                height: 1.3,
              ),
            ),

            const Spacer(),

            SvgPicture.asset(
              IconPath.profileArrowRight,
              width: AppSizes.szW24,
              height: AppSizes.szH24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromotions(ProfileController controller) {
    return Container(
      padding: EdgeInsets.all(AppSizes.szW12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
      ),
      child: InkWell(
        onTap: controller.navigateToPromotions,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
        child: Row(
          children: [
            Text(
              'Promotions',
              style: getTextStyle(
                fontSize: AppSizes.font20,
                fontWeight: FontWeight.w500,
                color: AppColors.textColor,
                height: 1.3,
              ),
            ),

            const Spacer(),

            SvgPicture.asset(
              IconPath.profileArrowRight,
              width: AppSizes.szW24,
              height: AppSizes.szH24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettings(ProfileController controller) {
    return Container(
      padding: EdgeInsets.all(AppSizes.szW12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settings',
            style: getTextStyle(
              fontSize: AppSizes.font20,
              fontWeight: FontWeight.w500,
              color: AppColors.textColor,
              height: 1.3,
            ),
          ),

          SizedBox(height: AppSizes.szH16),

          ProfileMenuItem(
            iconPath: IconPath.profilePassword,
            title: 'Password',
            onTap: controller.navigateToPassword,
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionPlan(ProfileController controller) {
    final planCode = StorageService.subscriptionPlan ?? '';
    final formattedPlanName = planCode.isNotEmpty 
        ? SubscriptionPlanController.formatPlanName(planCode)
        : 'View';
    
    return Container(
      padding: EdgeInsets.all(AppSizes.szW12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
      ),
      child: InkWell(
        onTap: controller.navigateToSubscriptionPlan,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
        child: Row(
          children: [
            Text(
              'Subscription Plan',
              style: getTextStyle(
                fontSize: AppSizes.font20,
                fontWeight: FontWeight.w500,
                color: AppColors.textColor,
                height: 1.3,
              ),
            ),

            const Spacer(),
            Text(
              formattedPlanName,
              style: getTextStyle(
                fontSize: AppSizes.font10,
                fontWeight: FontWeight.w500,
                color: Colors.orange,
                height: 1.3,
              ),
            ),

            SvgPicture.asset(
              IconPath.profileArrowRight,
              width: AppSizes.szW24,
              height: AppSizes.szH24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportHelp(ProfileController controller) {
    return Container(
      padding: EdgeInsets.all(AppSizes.szW12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Support & Help',
            style: getTextStyle(
              fontSize: AppSizes.font20,
              fontWeight: FontWeight.w500,
              color: AppColors.textColor,
              height: 1.3,
            ),
          ),

          SizedBox(height: AppSizes.szH24),

          Column(
            children: [
              ProfileMenuItem(
                iconPath: IconPath.profileSupport,
                title: 'Contact & Support',
                onTap: controller.navigateToContactSupport,
              ),

              // SizedBox(height: AppSizes.szH20),

              // ProfileMenuItem(
              //   iconPath: IconPath.profileRate,
              //   title: 'Rate App',
              //   onTap: controller.navigateToRateApp,
              // ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(ProfileController controller) {
    return Obx(
      () => GestureDetector(
        onTap: controller.isLoading.value ? null : controller.logout,
        child: Container(
          padding: EdgeInsets.all(AppSizes.szW12),
          decoration: BoxDecoration(
            color: AppColors.logoutRedBackground,
            borderRadius: BorderRadius.circular(AppSizes.szR12),
          ),
          child: Row(
            children: [
              Text(
                controller.isLoading.value ? 'Logging Out...' : 'Log Out',
                style: getTextStyle(
                  fontSize: AppSizes.font20,
                  fontWeight: FontWeight.w500,
                  color: AppColors.logoutRed,
                  height: 1.3,
                ),
              ),

              const Spacer(),

              SvgPicture.asset(
                IconPath.profileLogout,
                width: AppSizes.szW24,
                height: AppSizes.szH24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
