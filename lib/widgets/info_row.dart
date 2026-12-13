import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Label on the left, bold value on the right (Details and Claim Pack).
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.body.copyWith(color: AppColors.grey)),
          const SizedBox(width: AppSpacing.m),
          Expanded(child: Text(value, textAlign: TextAlign.right, style: AppText.bodyBold)),
        ],
      ),
    );
  }
}

/// White bordered container used for every card-like block.
class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.border, width: AppSizes.borderWidth),
      ),
      child: child,
    );
  }
}
