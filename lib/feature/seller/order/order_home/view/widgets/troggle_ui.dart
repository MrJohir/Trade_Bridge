import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/feature/seller/order/order_home/controller/order_home_controller.dart';

class StatusToggle extends StatelessWidget {
  const StatusToggle({super.key});

  OrderHomeController _resolveController() {
    if (Get.isRegistered<OrderHomeController>()) {
      return Get.find<OrderHomeController>();
    }
    return Get.put(OrderHomeController());
  }

  @override
  Widget build(BuildContext context) {
    final OrderHomeController controller = _resolveController();

    return Obx(() {
      final selectedStatus = controller.selectedStatus.value;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(8),
        decoration: ShapeDecoration(
          color: const Color(0xFFE7EDEE),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _StatusBox(
              label: 'Pending',
              isSelected: selectedStatus == OrderStatus.pending,
              activeColor: Colors.white,
              activeTextColor: const Color(0xFF666666),
              onTap: () => controller.setStatus(OrderStatus.pending),
            ),
            _StatusBox(
              label: 'Return',
              isSelected: selectedStatus == OrderStatus.returns,
              activeColor: Colors.white,
              activeTextColor: const Color(0xFF666666),
              onTap: () => controller.setStatus(OrderStatus.returns),
            ),
            _StatusBox(
              label: 'Delivered',
              isSelected: selectedStatus == OrderStatus.delivered,
              activeColor: const Color(0xFFE6FF2A),
              activeTextColor: const Color(0xFF0C4651),
              onTap: () => controller.setStatus(OrderStatus.delivered),
            ),
            _StatusBox(
              label: 'Cancelled',
              isSelected: selectedStatus == OrderStatus.cancelled,
              activeColor: Colors.white,
              activeTextColor: const Color(0xFF666666),
              onTap: () => controller.setStatus(OrderStatus.cancelled),
            ),
          ],
        ),
      );
    });
  }
}

class _StatusBox extends StatelessWidget {
  const _StatusBox({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.activeColor,
    required this.activeTextColor,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color activeColor;
  final Color activeTextColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: ShapeDecoration(
            color: isSelected ? activeColor : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? activeTextColor : const Color(0xFF666666),
                fontSize: 14,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
                height: 1.50,
                letterSpacing: -0.28,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
