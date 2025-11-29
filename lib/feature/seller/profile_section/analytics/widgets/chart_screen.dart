import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/profile_section/analytics/controller/analytics_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/analytics/models/analytics_models.dart';

class ChartScreen extends StatelessWidget {
  final AnalyticsController controller = Get.put(AnalyticsController());

  ChartScreen({super.key}) {
    controller.loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final model = controller.model.value;

      return Container(
        height: 350.h,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
        child: _buildContent(model),
      );
    });
  }

  Widget _buildContent(ChartModel model) {
    if (model.hasError) return _buildErrorView(model.error!);
    if (!model.hasData) return const Center(child: Text("No data available"));
    return _buildChartView(model);
  }

  Widget _buildErrorView(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, color: Colors.red, size: 48),
          const SizedBox(height: 16),
          Text(error),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: controller.refresh,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildChartView(ChartModel model) {
    return Column(
      children: [
        _buildHeader(model),
        const SizedBox(height: 16),
        _buildLegend(model),
        const SizedBox(height: 16),
        Expanded(child: _buildChart(model)),
      ],
    );
  }

  Widget _buildHeader(ChartModel model) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          model.title,
          style: getTextStyle(
            color: AppColors.black2424,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 5.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.black56, width: 1),
          ),
          child: DropdownButton<String>(
            value: model.timeRange ?? 'Last Months',
            padding: EdgeInsets.zero,

            items: [
              DropdownMenuItem(
                value: 'Last Months',
                child: Text(
                  'Last Months',
                  style: getTextStyle(
                    color: AppColors.black56,
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              DropdownMenuItem(
                value: 'Last 3 Months',
                child: Text('Last 3 Months'),
              ),
              DropdownMenuItem(
                value: 'Last 6 Months',
                child: Text('Last 6 Months'),
              ),
              DropdownMenuItem(
                value: 'Last 12 Months',
                child: Text('Last 12 Months'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                controller.changeTimeRange(value);
              }
            },
            underline: Container(),
            icon: const Icon(Icons.keyboard_arrow_down_outlined),
            borderRadius: BorderRadius.circular(8),
            style: const TextStyle(color: Colors.black, fontSize: 14),
            dropdownColor: Colors.white,
            isDense: true,
          ),
        ),
      ],
    );
  }

  Widget _buildLegend(ChartModel model) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: model.series.map((series) {
        return Padding(
          padding: const EdgeInsets.only(right: 20),
          child: Row(
            // mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            // crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: series.color,
                  shape: BoxShape.circle,
                ),
              ),
              // Container(
              //             width: 24.w,
              //             height: 24.h,
              //             margin: EdgeInsets.only(right: 8.w),
              //             decoration: BoxDecoration(shape: BoxShape.circle),
              //             child: ClipOval(child: image),
              //           ),
              const SizedBox(width: 6),
              Text(
                series.name,
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textColor,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildChart(ChartModel model) {
    return LineChart(
      LineChartData(
        lineBarsData: model.series.map((series) {
          return LineChartBarData(
            spots: series.data.map((d) => FlSpot(d.x, d.y)).toList(),
            isCurved: true,
            color: series.color,
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              checkToShowDot: (spot, barData) {
                return spot == barData.spots.last;
              },
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: Colors.blue,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: series.color.withValues(alpha: 0.2),
            ),
          );
        }).toList(),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              interval: 100,
              showTitles: true,
              reservedSize: 50,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.black1F,
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final labels = model.xLabels;

                for (int i = 0; i < labels.length; i++) {
                  if ((value - i).abs() < 0.3 && labels[i].isNotEmpty) {
                    return Padding(
                      padding: EdgeInsets.only(top: 8.0.h),
                      child: Text(
                        labels[i],
                        style: getTextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.black56,
                        ),
                      ),
                    );
                  }
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) =>
              FlLine(color: Colors.grey.shade200, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
      ),
    );
  }
}
