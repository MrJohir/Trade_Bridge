import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/seller/profile_section/analytics/models/analytics_models.dart';

/// Reusable chart widget that can be used across the app
/// Supports optional dropdown for time range selection
class ReusableChartWidget extends StatelessWidget {
  final ChartModel chartModel;
  final bool showDropdown;
  final String? selectedTimeRange;
  final List<String>? timeRangeOptions;
  final Function(String)? onTimeRangeChanged;
  final double height;
  final VoidCallback? onRefresh;

  const ReusableChartWidget({
    super.key,
    required this.chartModel,
    this.showDropdown = false,
    this.selectedTimeRange,
    this.timeRangeOptions,
    this.onTimeRangeChanged,
    this.height = 350,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: _buildContent(chartModel),
    );
  }

  Widget _buildContent(ChartModel model) {
    try {
      if (model.hasError) return _buildErrorView(model.error!);
      if (!model.hasData || model.series.isEmpty) {
        return const Center(child: Text("No data available"));
      }
      return _buildChartView(model);
    } catch (e) {
      AppLoggerHelper.error('Chart widget error: $e');
      return _buildErrorView('Failed to render chart: $e');
    }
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
          if (onRefresh != null)
            ElevatedButton(
              onPressed: onRefresh,
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }

  Widget _buildChartView(ChartModel model) {
    return Column(
      children: [
        if (showDropdown) _buildHeader(model),
        if (showDropdown) const SizedBox(height: 16),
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
        if (showDropdown && timeRangeOptions != null && onTimeRangeChanged != null)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.black56, width: 1),
            ),
            child: DropdownButton<String>(
              value: selectedTimeRange ?? 'Last Months',
              padding: EdgeInsets.zero,
              items: timeRangeOptions!.map((option) {
                return DropdownMenuItem(
                  value: option,
                  child: Text(
                    option,
                    style: getTextStyle(
                      color: AppColors.black56,
                      fontSize: 10,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null && onTimeRangeChanged != null) {
                  onTimeRangeChanged!(value);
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
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: series.color,
                  shape: BoxShape.circle,
                ),
              ),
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
    try {
      // Validate data before building chart
      if (model.series.isEmpty) {
        return const Center(child: Text("No chart data available"));
      }

      // Ensure all series have valid data
      final validSeries = model.series.where((series) => 
        series.data.isNotEmpty && 
        series.data.every((d) => d.x.isFinite && d.y.isFinite)
      ).toList();

      if (validSeries.isEmpty) {
        return const Center(child: Text("Invalid chart data"));
      }

      // Calculate appropriate intervals to prevent infinite loops
      final allYValues = validSeries
          .expand((series) => series.data.map((d) => d.y))
          .where((y) => y.isFinite)
          .toList();
      
      if (allYValues.isEmpty) {
        return const Center(child: Text("No valid data points"));
      }

      final maxY = allYValues.reduce((a, b) => a > b ? a : b);
      final minY = allYValues.reduce((a, b) => a < b ? a : b);
      final yRange = maxY - minY;
      final yInterval = yRange > 0 ? (yRange / 5).ceilToDouble() : 100.0;

      return LineChart(
        LineChartData(
          lineBarsData: validSeries.map((series) {
            return LineChartBarData(
              spots: series.data.map((d) => FlSpot(d.x, d.y)).toList(),
              isCurved: true,
              color: series.color,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                checkToShowDot: (spot, barData) {
                  return spot == barData.spots.last;
                },
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 4,
                    color: series.color,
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
                interval: yInterval,
                showTitles: true,
                reservedSize: 50,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: getTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.black1F,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                interval: 1, // Show every label
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= 0 && index < model.xLabels.length) {
                    final label = model.xLabels[index];
                    // Don't show empty labels
                    if (label.trim().isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: EdgeInsets.only(top: 8.0.h),
                      child: Text(
                        label,
                        style: getTextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                          color: AppColors.black56,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    );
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
            horizontalInterval: yInterval,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Colors.grey.shade200,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (model.xLabels.length - 1).toDouble(),
          minY: minY * 0.9, // Add some padding
          maxY: maxY * 1.1, // Add some padding
        ),
      );
    } catch (e) {
      AppLoggerHelper.error('Chart build error: $e');
      return _buildErrorView('Failed to build chart: $e');
    }
  }
}