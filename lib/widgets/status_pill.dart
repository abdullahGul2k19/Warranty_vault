import 'package:flutter/material.dart';
import '../models/purchase.dart';
import '../theme/app_theme.dart';

/// (text colour, background colour) for a status.
(Color, Color) statusColors(PurchaseStatus s) {
  switch (s) {
    case PurchaseStatus.active:
      return (AppColors.activeText, AppColors.activeBg);
    case PurchaseStatus.endingSoon:
      return (AppColors.soonText, AppColors.soonBg);
    case PurchaseStatus.expired:
      return (AppColors.expiredText, AppColors.expiredBg);
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});
  final PurchaseStatus status;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = statusColors(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: fg),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(status.label, style: AppText.caption.copyWith(color: fg, fontWeight: FontWeight.w500)),
    );
  }
}
