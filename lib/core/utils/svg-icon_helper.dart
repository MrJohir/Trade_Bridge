// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hamdann71/core/utils/sizer.dart';

class SvgIconHelper {
  const SvgIconHelper._(); // prevent instantiation

  static Widget buildIcon({
    required String assetPath,
    double? width,
    double? height,
    Color? color,
    BoxFit fit = BoxFit.contain,
    VoidCallback? onTap,
  }) {
    return SvgPicture.asset(
      assetPath,
      width: width ?? AppSizes.szW24,
      height: height ?? AppSizes.szH24,
      colorFilter: color != null
          ? ColorFilter.mode(color, BlendMode.srcIn)
          : null,
      fit: fit,
    );
  }

  static Widget buildIconWithTap({
    required String assetPath,
    double? width,
    double? height,
    Color? color,
    VoidCallback? onTap,
    BoxFit fit = BoxFit.contain,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
    BorderRadius? borderRadius,
  }) {
    final iconWidget = buildIcon(
      assetPath: assetPath,
      width: width,
      height: height,
      color: color,
      fit: fit,
    );

    if (onTap == null) return iconWidget;

    // Use InkWell for ripple effect
    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius ?? BorderRadius.circular(4),
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius ?? BorderRadius.circular(4),
        child: Padding(padding: padding, child: iconWidget),
      ),
    );
  }
}
