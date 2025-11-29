import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_text_feild.dart';
import 'package:hamdann71/feature/seller/product/add_product/controller/productfeild_controller.dart';

class AddMoreQuantityPrice extends StatelessWidget {
  AddMoreQuantityPrice({super.key});

  final ProductFieldController controller = Get.put(ProductFieldController());

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            ...List.generate(controller.quantityControllers.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: CommonTextFeild(
                        controller: controller.quantityControllers[index],
                        hintText: 'Product Quantity',
                        fillColor: Colors.white,
                        redius: 12,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: CommonTextFeild(
                        controller: controller.priceControllers[index],
                        hintText: 'Price',
                        fillColor: Colors.white,
                        redius: 12,
                      ),
                    ),
                  ],
                ),
              );
            }),
            SizedBox(height: 12.h),
            GestureDetector(
              onTap: () => controller.addField(),
              child: Container(
                width: double.infinity,
                height: 44.h,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDFFEA),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5E5E5)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Add More',
                      style: TextStyle(
                        color: const Color(0xFF0C4651),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.add,
                      color: const Color(0xFF0C4651),
                      size: 24.sp,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
