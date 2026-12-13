import 'package:flutter/material.dart';
import '../models/purchase.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/info_row.dart';
import '../widgets/status_pill.dart';

/// Screen 6 - Claim Pack (summary to show at the shop). FR07.
class ClaimPackScreen extends StatelessWidget {
  const ClaimPackScreen({super.key, required this.purchase});
  final Purchase purchase;

  Widget _periodRow(String title, Period? period) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.bodyBold),
                Text(period == null ? 'Not offered' : 'Ends ${formatDate(period.end)}', style: AppText.caption),
              ],
            ),
          ),
          if (period != null) StatusPill(status: period.status),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = purchase;
    return Scaffold(
      appBar: AppBar(title: const Text('Claim Pack')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.m),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(AppSizes.radius)),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CLAIM PACK', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                Text('Purchase summary for the shop or service centre',
                    style: TextStyle(fontSize: 12, color: Colors.white)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          InfoCard(
            child: Column(
              children: [
                InfoRow(label: 'Product', value: p.productName),
                InfoRow(label: 'Shop', value: p.shopName),
                InfoRow(label: 'Price', value: formatPrice(p.price)),
                InfoRow(label: 'Purchase date', value: formatDate(p.purchaseDate)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          InfoCard(
            child: Column(
              children: [
                _periodRow(p.replacementDays > 0 ? 'Replacement: ${p.replacementDays} days' : 'Replacement', p.replacement),
                const Divider(),
                _periodRow(p.warrantyMonths > 0 ? 'Warranty: ${p.warrantyMonths} months' : 'Warranty', p.warranty),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          const Text('Receipt image', style: AppText.section),
          const SizedBox(height: AppSpacing.s),
          Container(
            height: 180,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.thumbBg,
              borderRadius: BorderRadius.circular(AppSizes.radius),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(p.hasReceipt ? Icons.receipt_long_outlined : Icons.image_not_supported_outlined,
                    size: 40, color: AppColors.grey),
                const SizedBox(height: 4),
                Text(p.hasReceipt ? p.receiptFile! : 'No receipt attached', style: AppText.caption),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          const Text('Terms entered by the user. Confirm with the seller.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: AppColors.grey)),
          const SizedBox(height: AppSpacing.m),
          AppButton(label: 'Back to Details', type: AppButtonType.secondary, onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }
}
