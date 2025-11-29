import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/feature/seller/profile_section/contact_support/controllers/contact_support_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/contact_support/views/widgets/contact_support_textfield_widget.dart';

class ContactSupportScreen extends StatelessWidget {
  const ContactSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ContactSupportController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F2),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              /// app bar
              const CommonAppbar(
                title: 'Contact Support',
                showBackButton: true,
              ),

              SizedBox(height: 40.h),

              /// main content
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Form(
                    key: controller.formKey,
                    child: Column(
                      children: [
                        /// form fields
                        _buildFormFields(controller),

                        SizedBox(height: 40.h),

                        /// submit button
                        _buildSubmitButton(controller),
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

  /// build form fields section
  Widget _buildFormFields(ContactSupportController controller) {
    return Column(
      children: [
        /// subject field
        ContactSupportTextFieldWidget(
          controller: controller.subjectController,
          labelText: 'Subject',
          hintText: 'Write subject',
          validator: controller.validateSubject,
        ),

        SizedBox(height: 16.h),

        /// message field
        ContactSupportTextFieldWidget(
          controller: controller.messageController,
          labelText: 'Message',
          hintText: 'Write your message here...',
          validator: controller.validateMessage,
          maxLines: 5,
          height: 136.h,
        ),
      ],
    );
  }

  /// build submit button
  Widget _buildSubmitButton(ContactSupportController controller) {
    return Obx(
      () => CommonButton(
        text: 'Submit',
        onTap: controller.isLoading.value
            ? () {}
            : controller.submitSupportRequest,
        color: controller.isLoading.value
            ? const Color(0xFFE6FF2A).withValues(alpha: 0.5)
            : const Color(0xFFE6FF2A),
        textcolor: const Color(0xFF0C4651),
        height: 48.h,
      ),
    );
  }
}
