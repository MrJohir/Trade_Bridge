// ignore_for_file: file_names

import 'package:get/get.dart';
import 'package:hamdann71/core/utils/icon_path.dart';

class BuyerPreferencesController extends GetxController {
  /// Preference items with title & image
  final RxList<Map<String, String>> items = [
    {"title": "Fashion", "image": IconPath.fashionShopping},
    {"title": "Beauty", "image": IconPath.beautyMakeup},
    {"title": "Food", "image": IconPath.mothersDay},
    {"title": "Perfume", "image": IconPath.hyperRealistic},
  ].obs;

  /// Track selected items
  final RxList<String> selectedItems = <String>[].obs;

  /// Toggle selection
  void toggleSelection(String title) {
    if (selectedItems.contains(title)) {
      selectedItems.remove(title);
    } else {
      selectedItems.add(title);
    }
  }
}
