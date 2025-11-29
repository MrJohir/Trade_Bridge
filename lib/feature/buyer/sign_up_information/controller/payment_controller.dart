import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BuyerPaymentController extends GetxController {
  final cardNumberController = TextEditingController();
  final cardHolderEmailController = TextEditingController();
  final expiryController = TextEditingController();
  final cvvController = TextEditingController();

  var cardNumberError = RxnString();
  var cardHolderError = RxnString();
  var expiryError = RxnString();
  var cvvError = RxnString();

  bool validateAll() {
    bool isValid = true;

    if (cardNumberController.text.isEmpty ||
        cardNumberController.text.length < 16) {
      cardNumberError.value = "Enter a valid card number";
      isValid = false;
    } else {
      cardNumberError.value = null;
    }

    if (cardHolderEmailController.text.isEmpty) {
      cardHolderError.value = "Enter cardholder name";
      isValid = false;
    } else {
      cardHolderError.value = null;
    }

    if (expiryController.text.isEmpty ||
        !RegExp(r'^\d{2}/\d{2}$').hasMatch(expiryController.text)) {
      expiryError.value = "Enter expiry in MM/YY format";
      isValid = false;
    } else {
      expiryError.value = null;
    }

    if (cvvController.text.isEmpty || cvvController.text.length < 3) {
      cvvError.value = "Enter CVV";
      isValid = false;
    } else {
      cvvError.value = null;
    }

    return isValid;
  }

  void savePaymentInfo() {
    if (!validateAll()) return;

    debugPrint("Card Number: ${cardNumberController.text}");
    debugPrint("Card Holder: ${cardHolderEmailController.text}");
    debugPrint("Expiry: ${expiryController.text}");
    debugPrint("CVV: ${cvvController.text}");
  }

  @override
  void onClose() {
    cardNumberController.clear();
    cardHolderEmailController.clear();
    expiryController.clear();
    cvvController.clear();

    super.onClose();
  }
}
