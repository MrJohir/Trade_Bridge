import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BuyerSignupInformationController extends GetxController {
  // Text controllers
  final TextEditingController streetAddressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();

  // Dropdown states
  final states = <String>[
    "Dhaka",
    "Chattogram",
    "Rajshahi",
    "Khulna",
    "Barishal",
    "Sylhet",
    "Rangpur",
    "Mymensingh",
  ];

  // Cities mapped by state
  final Map<String, List<String>> cities = {
    "Dhaka": ["Dhaka City", "Gazipur", "Narsingdi"],
    "Chattogram": ["Chattogram City", "Cox's Bazar", "Feni"],
    "Rajshahi": ["Rajshahi City", "Bogura", "Pabna"],
    "Khulna": ["Khulna City", "Bagerhat", "Satkhira"],
    "Barishal": ["Barishal City", "Patuakhali", "Bhola"],
    "Sylhet": ["Sylhet City", "Moulvibazar", "Habiganj"],
    "Rangpur": ["Rangpur City", "Dinajpur", "Thakurgaon"],
    "Mymensingh": ["Mymensingh City", "Jamalpur", "Netrokona"],
  };

  // Selected dropdowns
  var selectedState = "Dhaka".obs;
  var selectedCity = "Dhaka City".obs;

  void selectState(String state) {
    selectedState.value = state;
    // auto select first city of that state
    selectedCity.value = cities[state]?.first ?? "";
  }

  void selectCity(String city) {
    selectedCity.value = city;
  }

  @override
  void onClose() {
    streetAddressController.dispose();
    cityController.dispose();
    postalCodeController.dispose();
    super.onClose();
  }
}
