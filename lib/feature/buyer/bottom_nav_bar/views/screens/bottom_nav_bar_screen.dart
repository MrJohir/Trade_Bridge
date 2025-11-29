import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/core/utils/svg-icon_helper.dart';
import 'package:hamdann71/feature/buyer/cart/views/screens/buyer_cart_screen.dart';
import 'package:hamdann71/feature/buyer/home_screen/views/screens/buyer_home_screen.dart';
import 'package:hamdann71/feature/buyer/order/views/screens/my_order_screen_B.dart';
import 'package:hamdann71/feature/buyer/profile_screen/views/screens/profile_screen_B.dart';
import 'package:hamdann71/feature/buyer/bottom_nav_bar/controllers/bottom_nav_bar_controller.dart';

class BottomNavbarScreen extends StatefulWidget {
  const BottomNavbarScreen({super.key});

  @override
  State<BottomNavbarScreen> createState() => _BottomNavbarScreenState();
}

class _BottomNavbarScreenState extends State<BottomNavbarScreen> {
  final BottomNavbarController controller = Get.put(BottomNavbarController());

  final List<Widget> screens = [
    BuyerHomeScreen(),

    MyOrderScreen(),
    BuyerCartScreen(),
    ProfileScreenB(),
  ];

  @override
  void initState() {
    // TokenController.instance.fetchNewAccessToken();
    super.initState();
  }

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
                    label: "Cart",
                    iconPath: IconPath.cartIcon,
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
