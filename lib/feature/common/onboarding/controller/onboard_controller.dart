import 'package:get/get.dart';

class OnboardController extends GetxController {
  /// Track current page index
  var currentPage = 0.obs;

  /// Titles and subtitles for onboarding
  final List<String> titles = [
    "Shop Home-Based Products – Delivered to Your Door",
    "Grow Your Home-Based Business with Us",
  ];

  final List<String> subtitles = [
    "Explore a wide range of unique, home-based products crafted with care and passion by local sellers.",
    "Showcase your handmade goods, custom products, or local services to a large, eager audience.",
  ];

  /// Update current page index
  void updatePage(int index) {
    currentPage.value = index;
  }
}
