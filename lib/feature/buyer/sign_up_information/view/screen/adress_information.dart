import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/common_widgets/common_text_feild.dart';
import 'package:hamdann71/core/common/common_widgets/custom_drop_down.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/buyer/sign_up_information/controller/information_controller.dart';
import 'package:hamdann71/feature/buyer/sign_up_information/view/screen/payment_setup.dart';

class BuyerAdressInformation extends StatelessWidget {
  BuyerAdressInformation({super.key});
  final BuyerSignupInformationController controller = Get.put(
    BuyerSignupInformationController(),
  );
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
            CommonAppbar(title: "Address Information", showBackButton: false),
            20.verticalSpace,
            //select states
            _title("State"),
            5.verticalSpace,
            Obx(
              () => CommonDropdownField<String>(
                value: controller.selectedState.value,
                hintText: "Select State",
                items: controller.states
                    .map(
                      (state) =>
                          DropdownMenuItem(value: state, child: Text(state)),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) controller.selectState(val);
                },
              ),
            ),
            20.verticalSpace,

            ///select city
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _title("city"),
                      5.verticalSpace,
                      Obx(
                        () => CommonDropdownField<String>(
                          value: controller.selectedCity.value,
                          hintText: "Select City",
                          items: controller
                              .cities[controller.selectedState.value]!
                              .map(
                                (city) => DropdownMenuItem(
                                  value: city,
                                  child: Text(city),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) controller.selectCity(val);
                          },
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
                      _title("Postal Code"),
                      CommonTextFeild(
                        controller: controller.postalCodeController,
                        hintText: "Postal Code",
                      ),
                    ],
                  ),
                ),
              ],
            ),

            ///address
            20.verticalSpace,
            _title("Street Address"),
            CommonTextFeild(
              controller: controller.streetAddressController,
              hintText: "Address",
            ),

            Expanded(child: SizedBox()),
            CommonButton(
              text: "Save Address",
              onTap: () {
                Get.to(() => BuyerPaymentSetup());
              },
            ),
            20.verticalSpace,
            CommonButton(
              color: Colors.transparent,
              bordercolor: AppColors.black56,
              text: "Skip",
              onTap: () {
                Get.to(() => BuyerPaymentSetup());
              },
            ),
          ],
        ),
      ),
    );
  }

  Text _title(String title) {
    return Text(
      title,
      style: getTextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w400,
        color: AppColors.black56,
      ),
    );
  }
}
