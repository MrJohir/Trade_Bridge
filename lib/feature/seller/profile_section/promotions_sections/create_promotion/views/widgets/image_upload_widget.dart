import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';

/// image upload widget for create promotion screen
class ImageUploadWidget extends StatelessWidget {
  final VoidCallback onTap;
  final String? imagePath;
  final File? imageFile;

  const ImageUploadWidget({
    super.key,
    required this.onTap,
    this.imagePath,
    this.imageFile,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 175.h,
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: const Color(0xffB3B3B3),
            style: BorderStyle.solid,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xffEFEFEF),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: _buildImagePreview(),
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    if (imageFile != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Image.file(
          imageFile!,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildUploadPlaceholder();
          },
        ),
      );
    }

    if (imagePath != null && imagePath!.isNotEmpty) {
      final path = imagePath!;

      if (_isNetworkPath(path)) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: Image.network(
            path,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildUploadPlaceholder();
            },
          ),
        );
      }

      if (_isLocalFilePath(path)) {
        final file = File(path);
        if (file.existsSync()) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Image.file(
              file,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _buildUploadPlaceholder();
              },
            ),
          );
        }
      }
    }

    return _buildUploadPlaceholder();
  }

  bool _isNetworkPath(String path) {
    final uri = Uri.tryParse(path);
    if (uri == null) return false;
    return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
  }

  bool _isLocalFilePath(String path) {
    if (path.startsWith('file://')) return true;
    if (path.startsWith('/')) return true;
    try {
      final uri = Uri.parse(path);
      return uri.scheme.isEmpty;
    } catch (_) {
      return false;
    }
  }

  /// build upload placeholder widget
  Widget _buildUploadPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.cloud_upload_outlined,
          size: 28.w,
          color: const Color(0xff898A8E),
        ),
        SizedBox(height: 16.h),
        SizedBox(
          width: 233.w,
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Upload an image',
                  style: getTextStyle(
                    fontSize: 12,
                    color: const Color(0xff0C4651),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextSpan(
                  text: ' ',
                  style: getTextStyle(
                    fontSize: 12,
                    color: const Color(0xff898A8E),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextSpan(
                  text: 'or drag and drop PNG, JPG,PDF up to 10 mb',
                  style: getTextStyle(
                    fontSize: 12,
                    color: const Color(0xff898A8E),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
