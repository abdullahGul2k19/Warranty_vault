import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum AppButtonType { primary, secondary, destructive, destructiveText }

/// One button for the whole app: 48 dp high, 12 dp radius, full width.
class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.label, required this.onPressed, this.type = AppButtonType.primary});
  final String label;
  final VoidCallback? onPressed;
  final AppButtonType type;

  @override
  Widget build(BuildContext context) {
    const shape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppSizes.radius)));
    const text = TextStyle(fontSize: 15, fontWeight: FontWeight.w500);
    const min = Size.fromHeight(AppSizes.minTouch);
    final child = Text(label);
    late final Widget button;
    switch (type) {
      case AppButtonType.primary:
        button = FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
              backgroundColor: AppColors.teal, foregroundColor: Colors.white,
              minimumSize: min, shape: shape, textStyle: text),
          child: child,
        );
      case AppButtonType.secondary:
        button = OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.surface, foregroundColor: AppColors.teal,
              side: const BorderSide(color: AppColors.teal, width: 1.5),
              minimumSize: min, shape: shape, textStyle: text),
          child: child,
        );
      case AppButtonType.destructive:
        button = FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
              backgroundColor: AppColors.expiredText, foregroundColor: Colors.white,
              minimumSize: min, shape: shape, textStyle: text),
          child: child,
        );
      case AppButtonType.destructiveText:
        button = TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
              foregroundColor: AppColors.expiredText, minimumSize: min, shape: shape, textStyle: text),
          child: child,
        );
    }
    return SizedBox(width: double.infinity, height: AppSizes.minTouch, child: button);
  }
}
