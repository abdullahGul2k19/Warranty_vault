import 'package:flutter/material.dart';

/// Central theme file: every colour, size and text style comes from here
/// (Assignment 1 style guide, section 5.5).
class AppColors {
  static const navy = Color(0xFF17324D);
  static const teal = Color(0xFF16756F);
  static const background = Color(0xFFF4F7FA);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFC9D5E1);
  static const grey = Color(0xFF4A5B6C);
  static const activeText = Color(0xFF0F5F5A);
  static const activeBg = Color(0xFFDFF3F1);
  static const soonText = Color(0xFF8A5300);
  static const soonBg = Color(0xFFFFF1D6);
  static const expiredText = Color(0xFFB3261E);
  static const expiredBg = Color(0xFFFDECEA);
  static const thumbBg = Color(0xFFE9EEF3);
  static const viewerBg = Color(0xFF0F2033);
  static const paper = Color(0xFFF5F0E6);
}

class AppSpacing {
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
}

class AppSizes {
  static const double minTouch = 48;
  static const double radius = 12;
  static const double navBarHeight = 64;
  static const double borderWidth = 1;
}

class AppText {
  static const title = TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: AppColors.navy);
  static const section = TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: AppColors.navy);
  static const body = TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: AppColors.navy);
  static const bodyBold = TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.navy);
  static const caption = TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.grey);
}

OutlineInputBorder _outline(Color c, [double w = AppSizes.borderWidth]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSizes.radius),
      borderSide: BorderSide(color: c, width: w),
    );

ThemeData buildAppTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.teal,
    onPrimary: Colors.white,
    secondary: AppColors.teal,
    surface: AppColors.surface,
    onSurface: AppColors.navy,
    error: AppColors.expiredText,
    onError: Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Roboto',
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navy,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontFamily: 'Roboto', fontSize: 22, fontWeight: FontWeight.w500, color: Colors.white),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      height: AppSizes.navBarHeight,
      indicatorColor: AppColors.activeBg,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final sel = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: sel ? FontWeight.w500 : FontWeight.w400,
          color: sel ? AppColors.teal : AppColors.grey,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final sel = states.contains(WidgetState.selected);
        return IconThemeData(size: 24, color: sel ? AppColors.teal : AppColors.grey);
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: 14),
      hintStyle: AppText.body.copyWith(color: AppColors.grey),
      border: _outline(AppColors.border),
      enabledBorder: _outline(AppColors.border),
      focusedBorder: _outline(AppColors.teal, 2),
      errorBorder: _outline(AppColors.expiredText),
      focusedErrorBorder: _outline(AppColors.expiredText, 2),
      errorStyle: AppText.caption.copyWith(color: AppColors.expiredText),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.teal,
      foregroundColor: Colors.white,
      shape: CircleBorder(),
    ),
  );
}
