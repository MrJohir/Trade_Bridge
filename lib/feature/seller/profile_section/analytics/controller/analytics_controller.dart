import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import '../models/analytics_models.dart';
import '../models/sales_trends_model.dart';
import '../models/seller_statistics_model.dart';
import '../models/promotions_analytics_model.dart';

class AnalyticsController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool isStatisticsLoading = false.obs;
  final RxBool isPromotionsLoading = false.obs;
  final NetworkCaller _networkCaller = NetworkCaller();
  final double averageCustomerSpend = 150.00;
  final double averageSpendChange = 15.0;
  final bool isSpendPositive = true;
  final double viewProgress = 0.8;
  final double detailsViewProgress = 0.6;
  final double addToCartProgress = 0.4;
  final double purchaseProgress = 0.2;
  final Rx<AnalyticsStats> stats = AnalyticsStats(
    total: 543,
    pending: 12000,
    resolved: 12000,
    averageResponseTime: "2.5s",
  ).obs;

  // Seller statistics reactive data
  final Rx<SellerStatisticsModel?> sellerStatistics = Rxn<SellerStatisticsModel>();

  @override
  void onInit() {
    super.onInit();
    loadAnalyticsData();
    loadSellerStatistics();
    loadPromotionsAnalyticsData();
  }


  final RxList<MetricItem> metrics = <MetricItem>[].obs;

  // Computed metrics based on API data
  List<MetricItem> get computedMetrics {
    final stats = sellerStatistics.value;
    if (stats == null) {
      // Return loading state metrics
      return [
        MetricItem(title: "Total Revenue", value: "Loading...", percentage: "", isPositive: true),
        MetricItem(title: "Total Orders", value: "Loading...", percentage: "", isPositive: true),
        MetricItem(title: "Conversion Rate", value: "Loading...", percentage: "", isPositive: true),
        MetricItem(title: "Products Sold", value: "Loading...", percentage: "", isPositive: true),
        MetricItem(title: "Avg. Order Value", value: "Loading...", percentage: "", isPositive: true),
      ];
    }

    return [
      MetricItem(
        title: "Total Revenue",
        value: "\$${stats.totalRevenue.toStringAsFixed(0)}",
        percentage: "",
        isPositive: true,
      ),
      MetricItem(
        title: "Total Orders",
        value: "${stats.totalOrders}",
        percentage: "",
        isPositive: true,
      ),
      MetricItem(
        title: "Conversion Rate",
        value: "${stats.conversionRate.toStringAsFixed(1)}%",
        percentage: "",
        isPositive: true,
      ),
      MetricItem(
        title: "Products Sold",
        value: "${stats.productsSold}",
        percentage: "",
        isPositive: true,
      ),
      MetricItem(
        title: "Avg. Order Value",
        value: "\$${stats.averageOrderValue}",
        percentage: "",
        isPositive: true,
      ),
    ];
  }

  List<PurchaseBehaviorItem> data = [
    PurchaseBehaviorItem(category: "Mobiles", value: 250, maxValue: 400),
    PurchaseBehaviorItem(category: "Home Goods", value: 300, maxValue: 400),
    PurchaseBehaviorItem(category: "Electronics", value: 200, maxValue: 400),
    PurchaseBehaviorItem(category: "Clothing", value: 350, maxValue: 400),
  ];



  void loadAnalyticsData() async {
    try {
      isLoading.value = true;
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 500));
      // Data is already initialized above
    } catch (e) {
      Get.snackbar('Error', 'Failed to load analytics data');
    } finally {
      isLoading.value = false;
    }
  }

  void updateStats(AnalyticsStats newStats) {
    stats.value = newStats;
  }

  void refreshData() {
    loadAnalyticsData();
    loadSellerStatistics();
    loadPromotionsAnalyticsData();
  }

  /// Load seller statistics from API
  Future<void> loadSellerStatistics() async {
    try {
      isStatisticsLoading.value = true;

      final String? sellerId = StorageService.userId;
      if (sellerId == null) {
        AppLoggerHelper.warning('Missing seller ID for statistics');
        return;
      }

      final url = ApiConstant.singleSellerStatisticsUrl(sellerId);
      AppLoggerHelper.debug('Fetching seller statistics from: $url');

      final response = await _networkCaller.getRequest(url);

      if (response.isSuccess && response.responseData != null) {
        final responseData = response.responseData as Map<String, dynamic>;
        
        // Extract data from the 'data' field in the response
        final data = responseData['data'] as Map<String, dynamic>? ?? {};
        
        sellerStatistics.value = SellerStatisticsModel.fromJson(data);
        AppLoggerHelper.info('Seller statistics loaded successfully');
      } else {
        AppLoggerHelper.error('Failed to load seller statistics: ${response.errorMessage}');
      }
    } catch (error) {
      AppLoggerHelper.error('Seller statistics error: $error');
    } finally {
      isStatisticsLoading.value = false;
    }
  }

  //-----------------chart configuration-----------------
  Rx<ChartModel> model = ChartModel(title: '', series: [], xLabels: []).obs;

  void loadData() async {
    model.value = model.value.copyWith(isLoading: true, error: null);
    await Future.delayed(Duration(seconds: 1));

    final revenue = ChartSeries(
      name: 'Revenue',
      color: const Color(0xFF8B5CF6),
      data: [
        ChartData(0, 200),
        ChartData(1, 350),
        ChartData(2, 620),
        ChartData(3, 580),
        ChartData(4, 700),
        ChartData(5, 620),
      ],
    );

    final orders = ChartSeries(
      name: 'Orders',
      color: const Color(0xFF3B82F6),
      data: [
        ChartData(0, 120),
        ChartData(1, 180),
        ChartData(2, 200),
        ChartData(3, 190),
        ChartData(4, 320),
        ChartData(5, 340),
      ],
    );

    model.value = ChartModel(
      title: 'Sale Trends',
      series: [revenue, orders],
      xLabels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'June'],
      timeRange: 'Last 6 Months',
    );
  }

  void changeTimeRange(String timeRange) async {
    model.value = model.value.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 500));

    List<ChartData> revenueData;
    List<ChartData> ordersData;
    List<String> labels;

    switch (timeRange) {
      case 'Last 3 Months':
        revenueData = [ChartData(0, 580), ChartData(1, 700), ChartData(2, 620)];
        ordersData = [ChartData(0, 190), ChartData(1, 320), ChartData(2, 340)];
        labels = ['Apr', 'May', 'June'];
        break;
      case 'Last 6 Months':
        revenueData = [
          ChartData(0, 200),
          ChartData(1, 350),
          ChartData(2, 620),
          ChartData(3, 580),
          ChartData(4, 70),
          ChartData(5, 620),
        ];
        ordersData = [
          ChartData(0, 120),
          ChartData(1, 180),
          ChartData(2, 200),
          ChartData(3, 190),
          ChartData(4, 320),
          ChartData(5, 340),
        ];
        labels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'June'];
        break;

      case 'Last 12 Months':
        revenueData = List.generate(
          12,
          (i) => ChartData(i.toDouble(), 200 + (i * 50)),
        );
        ordersData = List.generate(
          12,
          (i) => ChartData(i.toDouble(), 100 + (i * 20)),
        );
        labels = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        break;

      default:
        revenueData = [
          ChartData(0, 0), // dummy start (invisible or 0)
          ChartData(1, 700), // real value
          ChartData(2, 0), // dummy end
        ];
        ordersData = [ChartData(0, 0), ChartData(1, 210), ChartData(2, 0)];

        labels = ['', 'Jul', '']; // label only for center point
    }

    final revenue = ChartSeries(
      name: 'Revenue',
      color: const Color(0xFF8B5CF6),
      data: revenueData,
    );

    final orders = ChartSeries(
      name: 'Orders',
      color: const Color(0xFF3B82F6),
      data: ordersData,
    );

    model.value = ChartModel(
      title: 'Sale Trends',
      series: [revenue, orders],
      xLabels: labels,
      timeRange: timeRange,
    );
  }

  @override
  void refresh() {
    changeTimeRange(model.value.timeRange ?? 'Last 6 Months');
  }

  void clear() {
    model.value = ChartModel(title: '', series: [], xLabels: []);
  }
  //-----------------chart configuration end-----------------

  //------------- sales trends chart data--------------
  Rx<ChartModel> salesTrendsModel = ChartModel(
    title: 'Sales Trends',
    series: [],
    xLabels: [],
  ).obs;

  /// Fetch sales trends data from API
  Future<void> loadSalesTrendsData() async {
    try {
      salesTrendsModel.value = salesTrendsModel.value.copyWith(
        isLoading: true,
        error: null,
      );

      final String? sellerId = StorageService.userId;
      final String? token = StorageService.token;

      AppLoggerHelper.debug('Loading sales trends for seller: $sellerId');

      if (sellerId == null || token == null) {
        AppLoggerHelper.warning('Missing authentication data - sellerId: $sellerId, token: ${token != null ? 'present' : 'missing'}');
        salesTrendsModel.value = salesTrendsModel.value.copyWith(
          isLoading: false,
          error: 'User session expired. Please login again.',
        );
        return;
      }

      final url = ApiConstant.salesTrendsUrl(sellerId);
      AppLoggerHelper.debug('Fetching sales trends from: $url');

      final response = await _networkCaller.getRequest(
        ApiConstant.salesTrendsUrl(sellerId),
      );

      AppLoggerHelper.debug('API Response - isSuccess: ${response.isSuccess}');
      AppLoggerHelper.debug('API Response - statusCode: ${response.statusCode}');
      AppLoggerHelper.debug('API Response - errorMessage: ${response.errorMessage}');
      AppLoggerHelper.debug('API Response - responseData: ${response.responseData}');

      // Check if response has sales data (even if isSuccess is false due to missing 'success' field)
      bool hasValidData = response.responseData != null && 
                         response.responseData is Map<String, dynamic> &&
                         (response.responseData as Map<String, dynamic>).containsKey('totalSalesOrder') &&
                         (response.responseData as Map<String, dynamic>).containsKey('totalSalesRevenue');

      AppLoggerHelper.debug('hasValidData: $hasValidData');

      if ((response.isSuccess || response.statusCode == 200) && hasValidData) {
        AppLoggerHelper.debug('Raw API response: ${response.responseData}');
        AppLoggerHelper.debug('Response type: ${response.responseData.runtimeType}');

        // Handle different response formats safely
        Map<String, dynamic>? trendsData;
        
        AppLoggerHelper.debug('Processing response data...');
        
        if (response.responseData is Map<String, dynamic>) {
          final responseMap = response.responseData as Map<String, dynamic>;
          AppLoggerHelper.debug('Response is Map, keys: ${responseMap.keys.toList()}');
          
          // Check if data is wrapped in a 'data' key
          if (responseMap.containsKey('data')) {
            final dataValue = responseMap['data'];
            AppLoggerHelper.debug('Found data key, type: ${dataValue.runtimeType}, value: $dataValue');
            
            if (dataValue is Map<String, dynamic>) {
              trendsData = dataValue;
              AppLoggerHelper.debug('Using nested data: $trendsData');
            } else if (dataValue == null) {
              AppLoggerHelper.warning('Data key exists but value is null');
              salesTrendsModel.value = salesTrendsModel.value.copyWith(
                isLoading: false,
                error: 'No sales data available',
              );
              return;
            } else {
              AppLoggerHelper.warning('Data key exists but not a Map: ${dataValue.runtimeType}');
              // Try to use the main response instead
              trendsData = responseMap;
            }
          } else {
            trendsData = responseMap;
            AppLoggerHelper.debug('Using response directly: $trendsData');
          }
        } else if (response.responseData is String) {
          // Handle case where API returns a string (possibly empty or error message)
          final responseString = response.responseData as String;
          AppLoggerHelper.warning('API returned string response: "$responseString"');
          
          if (responseString.trim().isEmpty) {
            salesTrendsModel.value = salesTrendsModel.value.copyWith(
              isLoading: false,
              error: 'No sales data available',
            );
            return;
          } else {
            salesTrendsModel.value = salesTrendsModel.value.copyWith(
              isLoading: false,
              error: 'Invalid response format: $responseString',
            );
            return;
          }
        } else {
          AppLoggerHelper.warning('Unexpected response type: ${response.responseData.runtimeType}');
          salesTrendsModel.value = salesTrendsModel.value.copyWith(
            isLoading: false,
            error: 'Invalid response format from server',
          );
          return;
        }

        if (trendsData.isEmpty) {
          AppLoggerHelper.warning('Trends data is empty');
          salesTrendsModel.value = salesTrendsModel.value.copyWith(
            isLoading: false,
            error: 'No sales data available',
          );
          return;
        }

        AppLoggerHelper.debug('About to parse trends data: $trendsData');
        final salesTrends = SalesTrendsModel.fromJson(trendsData);
        AppLoggerHelper.debug('Sales trends parsed successfully: ${salesTrends.toJson()}');

        // Create chart data with the API response
        final revenueData = [
          ChartData(0, 0), // dummy start
          ChartData(1, salesTrends.totalSalesRevenue), // real value
          ChartData(2, 0), // dummy end
        ];

        final ordersData = [
          ChartData(0, 0), // dummy start
          ChartData(1, salesTrends.totalSalesOrder.toDouble()), // real value
          ChartData(2, 0), // dummy end
        ];

        final revenueSeries = ChartSeries(
          name: 'Revenue',
          color: const Color(0xFF8B5CF6),
          data: revenueData,
        );

        final ordersSeries = ChartSeries(
          name: 'Orders',
          color: const Color(0xFF3B82F6),
          data: ordersData,
        );

        salesTrendsModel.value = ChartModel(
          title: 'Sales Trends',
          series: [revenueSeries, ordersSeries],
          xLabels: ['Orders: ${salesTrends.totalSalesOrder}', 'Current Period', 'Revenue: \$${salesTrends.totalSalesRevenue.toStringAsFixed(0)}'],
        );

        AppLoggerHelper.debug('Sales trends chart model built successfully');
      } else {
        salesTrendsModel.value = salesTrendsModel.value.copyWith(
          isLoading: false,
          error: response.errorMessage.isEmpty ? 'Failed to load sales trends' : response.errorMessage,
        );
        AppLoggerHelper.error('Failed to load sales trends: ${response.errorMessage}');
      }
    } catch (error) {
      String errorMessage = 'Failed to load sales trends';
      
      if (error.toString().contains('FormatException')) {
        errorMessage = 'Invalid response format from server';
      } else if (error.toString().contains('type') && error.toString().contains('subtype')) {
        errorMessage = 'Unexpected data format received';
      } else if (error.toString().contains('SocketException')) {
        errorMessage = 'Network connection error';
      } else if (error.toString().contains('TimeoutException')) {
        errorMessage = 'Request timeout. Please try again.';
      }
      
      salesTrendsModel.value = salesTrendsModel.value.copyWith(
        isLoading: false,
        error: errorMessage,
      );
      AppLoggerHelper.error('Sales trends error: $error');
    }
  }

  void refreshSalesTrends() {
    loadSalesTrendsData();
  }
  //------------- sales trends chart data end--------------

  List<BarChartGroupData> getDummyData() {
    return [
      BarChartGroupData(
        x: 0,
        barRods: [BarChartRodData(toY: 200, color: Colors.orange, width: 22)],
      ),
      BarChartGroupData(
        x: 1,
        barRods: [BarChartRodData(toY: 150, color: Colors.orange, width: 22)],
      ),
      BarChartGroupData(
        x: 2,
        barRods: [BarChartRodData(toY: 350, color: Colors.orange, width: 22)],
      ),
    ];
  }

  //------------- promotional analytics chart data--------------
  Rx<ChartModel> promotionsModel = ChartModel(
    title: 'Promotions Analytics',
    series: [],
    xLabels: [],
  ).obs;

  /// Load promotions analytics data from API
  Future<void> loadPromotionsAnalyticsData() async {
    try {
      promotionsModel.value = promotionsModel.value.copyWith(
        isLoading: true,
        error: null,
      );

      final String? sellerId = StorageService.userId;
      if (sellerId == null) {
        AppLoggerHelper.warning('Missing seller ID for promotions analytics');
        promotionsModel.value = promotionsModel.value.copyWith(
          isLoading: false,
          error: 'User session expired. Please login again.',
        );
        return;
      }

      final url = ApiConstant.singleSellerAnalyticsUrl(sellerId);
      AppLoggerHelper.debug('Fetching promotions analytics from: $url');

      final response = await _networkCaller.getRequest(url);

      if (response.isSuccess && response.responseData != null) {
        final responseData = response.responseData as Map<String, dynamic>;
        final data = responseData['data'] as Map<String, dynamic>? ?? {};
        
        final promotionsData = PromotionsAnalyticsModel.fromJson(data);
        
        if (promotionsData.monthlyStats.isNotEmpty) {
          // Create chart series from API data
          final revenueData = <ChartData>[];
          final salesData = <ChartData>[];
          final labels = <String>[];

          for (int i = 0; i < promotionsData.monthlyStats.length; i++) {
            final stats = promotionsData.monthlyStats[i];
            revenueData.add(ChartData(i.toDouble(), stats.totalRevenue));
            salesData.add(ChartData(i.toDouble(), stats.totalSales.toDouble()));
            labels.add(_getMonthName(stats.month));
          }

          final revenueSeries = ChartSeries(
            name: 'Revenue',
            color: const Color(0xFF3B82F6),
            data: revenueData,
          );

          final salesSeries = ChartSeries(
            name: 'Sales',
            color: const Color(0xFF8B5CF6),
            data: salesData,
          );

          promotionsModel.value = ChartModel(
            title: 'Promotions Analytics',
            series: [revenueSeries, salesSeries],
            xLabels: labels,
          );
        } else {
          // Handle empty data case
          promotionsModel.value = promotionsModel.value.copyWith(
            isLoading: false,
            error: 'No promotions data available',
          );
        }

        AppLoggerHelper.info('Promotions analytics loaded successfully');
      } else {
        promotionsModel.value = promotionsModel.value.copyWith(
          isLoading: false,
          error: response.errorMessage.isEmpty ? 'Failed to load promotions analytics' : response.errorMessage,
        );
        AppLoggerHelper.error('Failed to load promotions analytics: ${response.errorMessage}');
      }
    } catch (error) {
      promotionsModel.value = promotionsModel.value.copyWith(
        isLoading: false,
        error: 'Failed to load promotions analytics',
      );
      AppLoggerHelper.error('Promotions analytics error: $error');
    }
  }

  /// Helper method to convert month number to month name
  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[(month - 1).clamp(0, 11)];
  }

  void loadPromotionsData() => loadPromotionsAnalyticsData();

  void changePromotionsTimeRange(String timeRange) async {
    promotionsModel.value = promotionsModel.value.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 500));

    List<ChartData> impressionsData;
    List<ChartData> clicksData;
    List<String> labels;

    switch (timeRange) {
      case 'Last 3 Months':
        impressionsData = [
          ChartData(0, 2500),
          ChartData(1, 3000),
          ChartData(2, 3200),
        ];
        clicksData = [ChartData(0, 700), ChartData(1, 850), ChartData(2, 780)];
        labels = ['Apr', 'May', 'June'];
        break;
      case 'Last 6 Months':
        impressionsData = [
          ChartData(0, 100),
          ChartData(1, 150),
          ChartData(2, 180),
          ChartData(3, 250),
          ChartData(4, 320),
          ChartData(5, 300),
        ];
        clicksData = [
          ChartData(0, 300),
          ChartData(1, 450),
          ChartData(2, 600),
          ChartData(3, 700),
          ChartData(4, 850),
          ChartData(5, 780),
        ];
        labels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'June'];
        break;

      case 'Last 12 Months':
        impressionsData = List.generate(
          12,
          (i) => ChartData(i.toDouble(), 1000 + (i * 200)),
        );
        clicksData = List.generate(
          12,
          (i) => ChartData(i.toDouble(), 300 + (i * 50)),
        );
        labels = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        break;

      default:
        impressionsData = [
          ChartData(0, 0), // dummy start (invisible or 0)
          ChartData(1, 2500), // real value
          ChartData(2, 0), // dummy end
        ];
        clicksData = [ChartData(0, 0), ChartData(1, 700), ChartData(2, 0)];

        labels = ['', 'Jul', '']; // label only for center point
    }

    final impressions = ChartSeries(
      name: 'Impressions',
      color: const Color(0xFF3B82F6),
      data: impressionsData,
    );

    final clicks = ChartSeries(
      name: 'Clicks',
      color: const Color(0xFF8B5CF6),
      data: clicksData,
    );

    promotionsModel.value = ChartModel(
      title: 'Promotions Analytics',
      series: [impressions, clicks],
      xLabels: labels,
      timeRange: timeRange,
    );
  }
}
