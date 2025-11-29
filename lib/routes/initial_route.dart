import 'package:flutter/material.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/feature/buyer/bottom_nav_bar/views/screens/bottom_nav_bar_screen.dart';
import 'package:hamdann71/feature/seller/bottom_navbar/view/screen/seller_bottom_navbar.dart';
import 'package:hamdann71/feature/common/onboarding/view/screen/onboarding_page.dart';
import 'package:hamdann71/feature/common/auth/view/screen/login_screen.dart';
import 'package:hamdann71/routes/app_routes.dart';
import 'package:hamdann71/feature/seller/pricing_plan/choose_plan/views/screens/choose_plan_screen.dart';

class InitialRoute {
  /// Returns the route name depending on login state and role
  static String getRoute() {
    if (!StorageService.hasCompletedOnboarding) {
      return AppRoute.getOnboardingScreen();
    }

    if (StorageService.hasToken()) {
      // User is logged in, check role
      final role = StorageService.role ?? '';
      if (role == 'Buyer') {
        return AppRoute.getBuyerBottomNavBarScreen();
      } else if (role == 'Seller') {
        return StorageService.isPaidPlan == true
            ? AppRoute.getSellerBottomNavbar()
            : AppRoute.getChoosePlan();
      } else {
        // Unknown role, fallback to onboarding
        return AppRoute.getOnboardingScreen();
      }
    } else {
      // User not logged in
      return AppRoute.getLoginScreen();
    }
  }

  /// Returns the actual screen widget if you prefer using `home:` instead of `initialRoute`
  static Widget getScreen() {
    if (!StorageService.hasCompletedOnboarding) {
      return OnboardingScreen();
    }

    if (StorageService.hasToken()) {
      final role = StorageService.role ?? '';
      if (role == 'Buyer') {
        return BottomNavbarScreen();
      } else if (role == 'Seller') {
        return StorageService.isPaidPlan
            ? SellerBottomNavbar()
            : const ChoosePlanScreen();
      } else {
        return OnboardingScreen();
      }
    } else {
      return LoginScreen();
    }
  }
}
