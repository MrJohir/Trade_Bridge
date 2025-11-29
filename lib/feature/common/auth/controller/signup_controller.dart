import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/utils/validator_helper.dart';

class SignupController extends GetxController {
  var selectedRole = ''.obs;

  // TextEditingControllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // Error messages
  var nameError = RxnString();
  var emailError = RxnString();
  var passwordError = RxnString();
  var confirmPasswordError = RxnString();

  // Password visibility
  var obscurePassword = true.obs;
  var obscureConfirmPassword = true.obs;

  // Select role
  void selectRole(String role) {
    selectedRole.value = role;
  }

  // Validate all fields
  bool validateAll() {
    nameError.value = ValidatorHelper.validateName(nameController.text);
    emailError.value = ValidatorHelper.validateEmail(emailController.text);
    passwordError.value = ValidatorHelper.validatePassword(
      passwordController.text,
    );
    confirmPasswordError.value = ValidatorHelper.validateConfirmPassword(
      confirmPasswordController.text,
      passwordController.text,
    );

    return nameError.value == null &&
        emailError.value == null &&
        passwordError.value == null &&
        confirmPasswordError.value == null;
  }
}
