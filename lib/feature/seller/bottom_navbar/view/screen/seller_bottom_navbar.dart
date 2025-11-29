import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/core/utils/svg-icon_helper.dart';
import 'package:hamdann71/feature/seller/bottom_navbar/controller/seller_bottom_navbar_sontroller.dart';
import 'package:hamdann71/feature/seller/home/controllers/seller_home_controller.dart';
import 'package:hamdann71/feature/seller/order/order_home/controller/order_home_controller.dart';
import 'package:hamdann71/feature/seller/order/order_home/view/screen/seller_order_home.dart';
import 'package:hamdann71/feature/seller/product/product_home/view/screen/product_home_screen.dart';

import '../../../profile_section/profile/views/screens/profile_screen.dart';
import '../../../home/views/screens/seller_home_screen.dart';

class SellerBottomNavbar extends StatelessWidget {
  SellerBottomNavbar({super.key}) {
    // Initialize controllers to keep them alive across navigation
    if (!Get.isRegistered<SellerHomeController>()) {
      Get.lazyPut(() => SellerHomeController(), fenix: true);
    }
    if (!Get.isRegistered<OrderHomeController>()) {
      Get.lazyPut(() => OrderHomeController(), fenix: true);
    }
  }
  final SellerBottomNavbarController controller = Get.put(
    SellerBottomNavbarController(),
  );

  final List<Widget> screens = [
    SellerHomeScreen(),
    SellerOrderHome(),
    ProductHomeScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Obx(() => screens[controller.selectedIndex.value]),
      bottomNavigationBar: Obx(() {
        final bottomInset = MediaQuery.of(context).padding.bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SizedBox(
              height: 90.h,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(
                    index: 0,
                    label: "Home",
                    iconPath: IconPath.homeIcon,
                  ),
                  _buildNavItem(
                    index: 1,
                    label: "Orders",
                    iconPath: IconPath.ordersIcon,
                  ),
                  _buildNavItem(
                    index: 2,
                    label: "product",
                    iconPath: IconPath.productIcon,
                  ),
                  _buildNavItem(
                    index: 3,
                    label: "Profile",
                    iconPath: IconPath.userProfileIcon,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String label,
    required String iconPath,
  }) {
    final bool isSelected = controller.selectedIndex.value == index;

    return GestureDetector(
      onTap: () => controller.changeIndex(index),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: AppSizes.szH6,
          horizontal: AppSizes.szW12,
        ),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xffFEF3C7) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgIconHelper.buildIcon(
              assetPath: iconPath,
              height: AppSizes.szH20,
              width: AppSizes.szW20,
              color: isSelected
                  ? const Color(0xff2563EB) // selected icon color
                  : const Color(0xff9CA3AF), // unselected icon color
            ),
            SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: AppSizes.font10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? const Color(0xff2563EB) // selected text color
                    : const Color(0xff9CA3AF), // unselected text color
              ),
            ),
          ],
        ),
      ),
    );
  }
}
