import 'package:get/get.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/buyer/product_category_details/controllers/product_category_details_controller.dart';

/// Service to handle app initialization tasks
class AppInitializationService extends GetxService {
  static AppInitializationService get instance => Get.find();

  @override
  Future<void> onInit() async {
    super.onInit();
    await _initializeApp();
  }

  /// Initialize the app with necessary data pre-loading
  Future<void> _initializeApp() async {
    try {
      AppLoggerHelper.info('Starting app initialization...');

      // No more pre-fetching since we removed caching
      // App will fetch data when needed from API directly
      AppLoggerHelper.info(
        'App initialization completed successfully (no pre-fetching)',
      );
    } catch (error) {
      AppLoggerHelper.error('App initialization failed', error);
    }
  }

  /// Force refresh all data (no caching involved anymore)
  Future<void> refreshAllData() async {
    try {
      AppLoggerHelper.info('Clearing any remaining data...');

      final categoryController = ProductCategoryDetailsController.instance;
      categoryController
          .clearCache(); // This just clears current data, no cache involved

      AppLoggerHelper.info(
        'Data cleared successfully - fresh data will be fetched when needed',
      );
    } catch (error) {
      AppLoggerHelper.error('Failed to clear data', error);
    }
  }
}
