import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.message});
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.grey),
            const SizedBox(height: AppSpacing.s),
            Text(title, style: AppText.section, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(message, style: AppText.caption, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
