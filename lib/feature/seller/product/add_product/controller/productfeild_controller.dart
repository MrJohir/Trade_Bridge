import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductFieldController extends GetxController {
  static ProductFieldController get instance => Get.find();
  
  // List of TextEditingControllers
  var quantityControllers = <TextEditingController>[].obs;
  var priceControllers = <TextEditingController>[].obs;

  @override
  void onInit() {
    super.onInit();
    addField(); // Add initial field
  }

  void addField() {
    quantityControllers.add(TextEditingController());
    priceControllers.add(TextEditingController());
  }

  void removeField(int index) {
    quantityControllers[index].dispose();
    priceControllers[index].dispose();
    quantityControllers.removeAt(index);
    priceControllers.removeAt(index);
  }

  @override
  void onClose() {
    for (var controller in quantityControllers) {
      controller.dispose();
    }
    for (var controller in priceControllers) {
      controller.dispose();
    }
    super.onClose();
  }
}
