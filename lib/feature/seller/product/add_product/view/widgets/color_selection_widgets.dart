import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class SelectColor extends StatelessWidget {
  const SelectColor({
    super.key,
    required this.colorOptions,
    required this.selectedColors,
    required this.onToggle,
  });

  final Map<String, Color> colorOptions;
  final RxList<String> selectedColors;
  final void Function(String hex) onToggle;

  @override
  Widget build(BuildContext context) {
    final colorHexes = colorOptions.keys.toList(); // ['#FF0000', ...]

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: colorHexes.length,
      separatorBuilder: (_, __) => 10.horizontalSpace,
      itemBuilder: (context, index) {
        final hex = colorHexes[index];
        final color = colorOptions[hex]!; // actual Color object

        return Obx(() {
          final isSelected = selectedColors.contains(hex);

          return GestureDetector(
            onTap: () => onToggle(hex),
            child: Container(
              height: 40.w,
              width: 40.w,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: isSelected
                    ? Border.all(color: Colors.black, width: 2)
                    : null,
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                  : null,
            ),
          );
        });
      },
    );
  }
}
