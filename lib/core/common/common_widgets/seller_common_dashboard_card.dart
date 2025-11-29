import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';

class SellerCommonDashboardCard extends StatefulWidget {
  final String title;
  final String count; // keep as String
  final String assetPath;
  final Color cncolor;
  final Color countcolor;

  const SellerCommonDashboardCard({
    super.key,
    required this.title,
    required this.count,
    required this.assetPath,
    required this.cncolor,
    required this.countcolor,
  });

  @override
  State<SellerCommonDashboardCard> createState() =>
      _SellerCommonDashboardCardState();
}

class _SellerCommonDashboardCardState extends State<SellerCommonDashboardCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _animation;
  int targetCount = 0;

  @override
  void initState() {
    super.initState();
    targetCount = int.tryParse(widget.count) ?? 0;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    _animation = IntTween(
      begin: 0,
      end: targetCount,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant SellerCommonDashboardCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count) {
      targetCount = int.tryParse(widget.count) ?? 0;
      _animation = IntTween(
        begin: 0,
        end: targetCount,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Color(0xFFE5E5E5)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(4.r),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: _renderAsset(widget.assetPath),
                ),
                SizedBox(width: 4),
                Expanded(
                  child: Text(
                    widget.title,
                    style: getTextStyle(
                      color: Color(0xFF484848),
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Text(
                  "${_animation.value}",
                  style: getTextStyle(
                    color: widget.countcolor,
                    fontSize: 32.sp,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

Widget _renderAsset(String path) {
  if (path.toLowerCase().endsWith('.svg')) {
    return SvgPicture.asset(path, height: 32, width: 32, fit: BoxFit.cover);
  } else {
    return Image.asset(path, height: 32, width: 32, fit: BoxFit.cover);
  }
}
