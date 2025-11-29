import 'package:flutter/material.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/analytics_models.dart';

class PurchaseBehaviorChart extends StatelessWidget {
  final List<PurchaseBehaviorItem> data;

  const PurchaseBehaviorChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300.h,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Purchase Behaviour',
            style: getTextStyle(
              color: AppColors.black56,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          20.verticalSpace,
          Expanded(
            child: SfCartesianChart(
              primaryXAxis: CategoryAxis(
                majorGridLines: MajorGridLines(width: 0),
                axisLine: AxisLine(width: 0),
                labelStyle: getTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.black56,
                ),
              ),
              primaryYAxis: NumericAxis(
                minimum: 0,
                maximum: 600,
                interval: 100,
                majorTickLines: MajorTickLines(size: 0),
                axisLine: AxisLine(width: 0),
                labelStyle: getTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.black56,
                ),
              ),

              series: <CartesianSeries>[
                BarSeries<PurchaseBehaviorItem, String>(
                  dataSource: data,
                  xValueMapper: (PurchaseBehaviorItem item, _) => item.category,
                  yValueMapper: (PurchaseBehaviorItem item, _) => item.value,
                  color: const Color(0xFFFF6B35),
                  dataLabelSettings: DataLabelSettings(isVisible: true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
