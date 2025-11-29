import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

class ProfileAvatar extends StatelessWidget {
  final String? imageUrl;
  final String userName;
  final double size;

  const ProfileAvatar({
    super.key,
    this.imageUrl,
    required this.userName,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.w,
      height: size.h,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        shape: BoxShape.circle,
      ),
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? ClipOval(
              child: Image.network(
                imageUrl!,
                width: size.w,
                height: size.h,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _buildPlaceholder(),
              ),
            )
          : _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return Icon(
      Icons.person,
      size: (size * 0.6).w,
      color: AppColors.subtitle89,
    );
  }
}
