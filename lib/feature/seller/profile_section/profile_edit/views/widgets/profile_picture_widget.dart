import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/core/utils/image_path.dart';
import 'package:hamdann71/core/utils/sizer.dart';

class ProfilePictureWidget extends StatelessWidget {
  final VoidCallback onEditTap;
  final String? imageUrl;
  final File? selectedImageFile;

  const ProfilePictureWidget({
    super.key,
    required this.onEditTap,
    this.imageUrl,
    this.selectedImageFile,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        children: [
          // profile picture
          Container(
            width: AppSizes.szW120,
            height: AppSizes.szH120,
            decoration: const BoxDecoration(shape: BoxShape.circle),
            child: ClipOval(
              child: selectedImageFile != null
                  ? Image.file(
                      selectedImageFile!,
                      width: AppSizes.szW120,
                      height: AppSizes.szH120,
                      fit: BoxFit.cover,
                    )
                  : (imageUrl != null && imageUrl!.isNotEmpty)
                      ? CachedNetworkImage(
                          imageUrl: imageUrl!,
                          width: AppSizes.szW120,
                          height: AppSizes.szH120,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Image.asset(
                            ImagePath.profileAvatar,
                            width: AppSizes.szW120,
                            height: AppSizes.szH120,
                            fit: BoxFit.cover,
                          ),
                          errorWidget: (context, url, error) => Image.asset(
                            ImagePath.profileAvatar,
                            width: AppSizes.szW120,
                            height: AppSizes.szH120,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Image.asset(
                          ImagePath.profileAvatar,
                          width: AppSizes.szW120,
                          height: AppSizes.szH120,
                          fit: BoxFit.cover,
                        ),
            ),
          ), // edit button
          Positioned(
            bottom: 0,
            right: 0,
            child: InkWell(
              onTap: onEditTap,
              borderRadius: BorderRadius.circular(AppSizes.szR16),
              child: Container(
                width: AppSizes.szW32,
                height: AppSizes.szH32,
                decoration: BoxDecoration(
                  color: const Color(0xffE7EDEE),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: SvgPicture.asset(
                    IconPath.profileEdit,
                    width: AppSizes.szW24,
                    height: AppSizes.szH24,
                    colorFilter: const ColorFilter.mode(
                      Color(0xff0C4651),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
