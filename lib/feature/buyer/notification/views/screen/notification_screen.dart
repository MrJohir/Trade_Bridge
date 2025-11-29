import 'package:flutter/material.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:hamdann71/feature/buyer/notification/controllers/notification_conrtoller.dart';
import 'package:hamdann71/feature/buyer/notification/views/widgets/notification_widget.dart';
import 'package:hamdann71/feature/buyer/notification/views/widgets/notification_shimmer.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = NotificationController.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: Column(
        children: [
          // This moves the text to the right
          // Padding(
          //   padding: const EdgeInsets.symmetric(
          //     horizontal: 16.0,
          //     vertical: 8.0,
          //   ),
          //   child: Row(
          //     mainAxisAlignment: MainAxisAlignment.end,
          //     children: [
          //       Obx(
          //         () => GestureDetector(
          //           onTap: () {
          //             // Handle "Mark all as read" action
          //           },
          //           child: controller.notificationModelList.isNotEmpty
          //               ? Text(
          //                   'Mark all as read',
          //                   style: TextStyle(
          //                     fontWeight: FontWeight.w500,
          //                     color: Color(0xFF37B874),
          //                   ),
          //                 )
          //               : SizedBox.shrink(),
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
          Obx(() {
            if (controller.isLoading) {
              return Expanded(
                child: ListView.separated(
                  itemCount: 20,
                  separatorBuilder: (_, __) => const Divider(height: 0),
                  itemBuilder: (context, index) => const NotificationShimmer(),
                ),
              );
            }

            if (controller.notificationModelList.isEmpty) {
              return Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.notifications_off_outlined,
                        size: 72,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No notifications',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 32.0),
                        child: Text(
                          'You have no new notifications at the moment.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => controller.fetchAllNotifications(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Refresh'),
                        style: ElevatedButton.styleFrom(
                          // elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Ensure RefreshIndicator wraps the scrollable directly.
            return Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await controller.fetchAllNotifications();
                },
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: controller.notificationModelList.length,
                  itemBuilder: (context, index) {
                    return NotificationWidget(
                      notificationModel:
                          controller.notificationModelList[index],
                    );
                  },
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
