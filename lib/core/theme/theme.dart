import 'package:flutter/material.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

class AppTheme {
  // Single light theme
  static final ThemeData lightTheme = ThemeData(
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.backgroundColor,
      shadowColor: Colors.transparent,
      centerTitle: true,
      scrolledUnderElevation: 0,
    ),
    brightness: Brightness.light,
    primarySwatch: Colors.blue,
    scaffoldBackgroundColor: AppColors.backgroundColor, // full app background
  );
}
