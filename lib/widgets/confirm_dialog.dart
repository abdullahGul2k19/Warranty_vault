import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'app_button.dart';

/// Confirmation dialog (FR04). Returns true when the user confirms.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppText.section),
            const SizedBox(height: AppSpacing.s),
            Text(message, style: AppText.body),
            const SizedBox(height: AppSpacing.l),
            Row(
              children: [
                Expanded(
                    child: AppButton(
                        label: 'Cancel', type: AppButtonType.secondary, onPressed: () => Navigator.pop(ctx, false))),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                    child: AppButton(
                        label: confirmLabel, type: AppButtonType.destructive, onPressed: () => Navigator.pop(ctx, true))),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}
