import 'package:get/get.dart';

class BottomNavbarController extends GetxController {
  static BottomNavbarController get instance => Get.find();

  RxInt selectedIndex = 0.obs;


  void changeIndex(int index) {
    selectedIndex.value = index;
  }

  void backToHome() {
    selectedIndex.value = 0;
  }
}
