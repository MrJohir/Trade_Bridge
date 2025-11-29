import 'package:get/get.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/buyer/notification/models/buyer_notification_model.dart';

class NotificationController extends GetxController {
  static NotificationController get instance => Get.find();

  final RxList<BuyerNotificationModel> _notificationModelList =
      <BuyerNotificationModel>[].obs;
  List<BuyerNotificationModel> get notificationModelList =>
      _notificationModelList;

  final RxBool _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  @override
  void onInit() {
    super.onInit();
    fetchAllNotifications();
  }

  // Simulate fetching notifications from an API
  Future<void> fetchAllNotifications() async {
    _notificationModelList.clear();
    _isLoading.value = true;

    final userId = StorageService.userId ?? 'User ID not found';

    AppLoggerHelper.warning('Fetching notifications for userId: $userId');

    final ResponseData response = await NetworkCaller().getRequest(
      ApiConstant.getAllNotificationsUrl(userId),
    );

    if (response.isSuccess) {
      _isLoading.value = false;
      for (var item in response.responseData['data']) {
        _notificationModelList.add(BuyerNotificationModel.fromJson(item));
      }
    }
  }
}
