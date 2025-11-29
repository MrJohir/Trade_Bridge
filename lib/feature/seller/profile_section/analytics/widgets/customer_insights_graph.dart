import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/profile_section/analytics/models/analytics_models.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class CustomerInsightsGraph extends StatelessWidget {
  final double newCustomerPercentage;
  final double returningCustomerPercentage;

  const CustomerInsightsGraph({
    super.key,
    required this.newCustomerPercentage,
    required this.returningCustomerPercentage,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 450.h,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Customer Insights',
            style: getTextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.black2424,
            ),
          ),
          SfCircularChart(
            legend: Legend(
              isVisible: true,
              orientation: LegendItemOrientation.vertical,
              position: LegendPosition.bottom,
              legendItemBuilder:
                  (String name, dynamic series, dynamic point, int index) {
                    final customerData =
                        series.dataSource[index] as CustomerData;
                    final Image image = customerData.category == 'New Customers'
                        ? Image.asset('assets/icons/orange_color.png')
                        : Image.asset('assets/icons/bluecolor.png');

                    return SizedBox(
                      height: 24.h,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 24.w,
                            height: 24.h,
                            margin: EdgeInsets.only(right: 8.w),
                            decoration: BoxDecoration(shape: BoxShape.circle),
                            child: ClipOval(child: image),
                          ),
                          Text(
                            name,
                            style: getTextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                              color: AppColors.black2424,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
            ),

            series: <CircularSeries>[
              DoughnutSeries<CustomerData, String>(
                dataSource: [
                  CustomerData('New Customers', newCustomerPercentage),
                  CustomerData(
                    'Returning Customers',
                    returningCustomerPercentage,
                  ),
                ],

                xValueMapper: (CustomerData data, _) => data.category,
                yValueMapper: (CustomerData data, _) => data.percentage,
                dataLabelSettings: DataLabelSettings(
                  isVisible: true,
                  textStyle: getTextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                  labelPosition: ChartDataLabelPosition.outside,
                  // labelIntersectAction: LabelIntersectAction.shift,
                ),
                pointColorMapper: (CustomerData data, _) =>
                    data.category == 'New Customers'
                    ? Color(0xffF68D2B)
                    : AppColors.blue344BFD,
                innerRadius: '50%',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
