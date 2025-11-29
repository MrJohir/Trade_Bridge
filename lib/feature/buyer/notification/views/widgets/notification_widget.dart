import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/feature/buyer/notification/models/buyer_notification_model.dart';

class NotificationWidget extends StatelessWidget {
  const NotificationWidget({super.key, required this.notificationModel});

  final BuyerNotificationModel notificationModel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.0.sp),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundImage: NetworkImage(
              notificationModel.userProfile ?? 'assets/images/user-avatar.png',
            ),
            radius: 24.0.sp,
          ),
          SizedBox(width: 12.0.w),
          SizedBox(
            width: 230.0.w,
            child: Text(
              notificationModel.body ?? 'No message',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          Spacer(),
          Text(
            relativeTime,
            style: TextStyle(fontSize: 12.0.sp, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  String get relativeTime {
    final now = DateTime.now();
    final difference = now.difference(notificationModel.createdAt ?? now);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hr';
    } else if (difference.inDays < 30) {
      return '${difference.inDays} d';
    } else if (difference.inDays < 365) {
      return '${(difference.inDays / 30).floor()} mon';
    } else {
      return '${(difference.inDays / 365).floor()} yr';
    }
  }
}
