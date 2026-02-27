import 'package:flutter/material.dart';
import 'colors.dart';

class AppTextStyles {
  static const headingWhite = TextStyle(
    fontSize: 46,
    fontWeight: FontWeight.bold,
    color: AppColors.dark,
  );

  static const headingAccent = TextStyle(
    fontSize: 46,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
  );

  static const subheading = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w500,
    color: AppColors.dark,
  );

  static const subheadingAccent = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w500,
    color: AppColors.primary,
  );

  static const body = TextStyle(
    fontSize: 15,
    color: AppColors.grey,
    height: 1.7,
  );

  static const navItem = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.dark,
  );
}