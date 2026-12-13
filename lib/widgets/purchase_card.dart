import 'package:flutter/material.dart';
import '../models/purchase.dart';
import '../theme/app_theme.dart';
import 'status_pill.dart';

class PurchaseCard extends StatelessWidget {
  const PurchaseCard({super.key, required this.purchase, required this.onTap});
  final Purchase purchase;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radius),
        side: const BorderSide(color: AppColors.border, width: AppSizes.borderWidth),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(purchase.productName,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.section),
                  ),
                  const SizedBox(width: AppSpacing.s),
                  StatusPill(status: purchase.status),
                ],
              ),
              const SizedBox(height: 4),
              Text(purchase.shopName, style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text('${formatPrice(purchase.price)} · ${formatDate(purchase.purchaseDate)}',
                  style: AppText.caption),
            ],
          ),
        ),
      ),
    );
  }
}
