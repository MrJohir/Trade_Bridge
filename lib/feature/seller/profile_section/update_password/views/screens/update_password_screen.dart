import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/feature/seller/profile_section/update_password/controllers/update_password_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/update_password/views/widgets/update_password_textfield_widget.dart';

class UpdatePasswordScreen extends StatelessWidget {
  const UpdatePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UpdatePasswordController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F2),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              /// app bar
              const CommonAppbar(title: 'Password', showBackButton: true),

              SizedBox(height: 48.h),

              /// main content
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Form(
                    key: controller.formKey,
                    child: Column(
                      children: [
                        /// password fields
                        _buildPasswordFields(controller),

                        SizedBox(height: 40.h),

                        /// update password button
                        _buildUpdateButton(controller),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// build password fields section
  Widget _buildPasswordFields(UpdatePasswordController controller) {
    return Column(
      children: [
        /// current password field
        Obx(
          () => UpdatePasswordTextFieldWidget(
            controller: controller.currentPasswordController,
            labelText: 'Current Password',
            hintText: '******************',
            obscureText: !controller.isCurrentPasswordVisible.value,
            onSuffixIconTap: controller.toggleCurrentPasswordVisibility,
            validator: controller.validateCurrentPassword,
          ),
        ),

        SizedBox(height: 24.h),

        /// new password field
        Obx(
          () => UpdatePasswordTextFieldWidget(
            controller: controller.newPasswordController,
            labelText: 'New Password',
            hintText: '******************',
            obscureText: !controller.isNewPasswordVisible.value,
            onSuffixIconTap: controller.toggleNewPasswordVisibility,
            validator: controller.validateNewPassword,
          ),
        ),

        SizedBox(height: 24.h),

        /// confirm password field
        Obx(
          () => UpdatePasswordTextFieldWidget(
            controller: controller.confirmPasswordController,
            labelText: 'Confirm Password',
            hintText: '******************',
            obscureText: !controller.isConfirmPasswordVisible.value,
            onSuffixIconTap: controller.toggleConfirmPasswordVisibility,
            validator: controller.validateConfirmPassword,
          ),
        ),
      ],
    );
  }

  /// build update password button
  Widget _buildUpdateButton(UpdatePasswordController controller) {
    return Obx(
      () => CommonButton(
        text: 'Update Password',
        onTap: controller.isLoading.value ? () {} : controller.updatePassword,
        color: controller.isLoading.value
            ? const Color(0xFFE6FF2A).withValues(alpha: 0.5)
            : const Color(0xFFE6FF2A),
        textcolor: const Color(0xFF0C4651),
        height: 48.h,
      ),
    );
  }
}
