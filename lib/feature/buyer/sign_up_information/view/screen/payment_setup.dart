import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/common_widgets/common_text_feild.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/buyer/sign_up_information/controller/payment_controller.dart';
import 'package:hamdann71/feature/buyer/sign_up_information/view/screen/preferences.dart';

class BuyerPaymentSetup extends StatelessWidget {
  BuyerPaymentSetup({super.key});
  final BuyerPaymentController controller = Get.put(BuyerPaymentController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
          left: 16.w,
          right: 16.w,
          top: 60.h,
          bottom: 50.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CommonAppbar(title: 'Payment Setup', showBackButton: false),
            20.verticalSpace,
            Text(
              "Let us know your shopping preferences to offer better recommendations!",
              style: getTextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.black56,
              ),
              textAlign: TextAlign.center,
            ),
            20.verticalSpace,
            Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Card Number", style: TextStyle(fontSize: 16)),
                  5.verticalSpace,
                  CommonTextFeild(
                    controller: controller.cardNumberController,
                    hintText: "1234 5678 9012 3456",
                    keyboardType: TextInputType.number,
                  ),
                  if (controller.cardNumberError.value != null)
                    Text(
                      controller.cardNumberError.value!,
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),

                  if (controller.cardHolderError.value != null)
                    Text(
                      controller.cardHolderError.value!,
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  20.verticalSpace,

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Expiry Date", style: TextStyle(fontSize: 16)),
                            5.verticalSpace,
                            CommonTextFeild(
                              controller: controller.expiryController,
                              hintText: "MM/YY",
                              keyboardType: TextInputType.datetime,
                            ),
                            if (controller.expiryError.value != null)
                              Text(
                                controller.expiryError.value!,
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                      10.horizontalSpace,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("CVV", style: TextStyle(fontSize: 16)),
                            5.verticalSpace,
                            CommonTextFeild(
                              controller: controller.cvvController,
                              hintText: "123",
                              keyboardType: TextInputType.number,
                              isPassword: true,
                              obscureText: true,
                            ),
                            if (controller.cvvError.value != null)
                              Text(
                                controller.cvvError.value!,
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  20.verticalSpace,
                  Text("Card Holder Email", style: TextStyle(fontSize: 16)),
                  10.verticalSpace,
                  CommonTextFeild(
                    controller: controller.cardHolderEmailController,
                    hintText: "John Doe",
                  ),
                ],
              ),
            ),
            Expanded(child: SizedBox()),
            CommonButton(
              text: "Save Payment",
              onTap: () {
                controller.savePaymentInfo();
                Get.to(() => BuyerPreferences());
              },
            ),
            10.verticalSpace,
            CommonButton(
              color: Colors.white,

              bordercolor: AppColors.black56,

              text: "Skip",
              onTap: () {
                Get.to(() => BuyerPreferences());
              },
            ),
          ],
        ),
      ),
    );
  }
}
