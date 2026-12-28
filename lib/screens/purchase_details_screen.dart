import 'package:flutter/material.dart';
import '../data/app_settings.dart';
import '../data/image_service.dart';
import '../data/purchase_store.dart';
import '../models/purchase.dart';
import '../navigation/app_nav.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/info_row.dart';
import '../widgets/receipt_image.dart';
import '../widgets/status_pill.dart';

/// Screen 4 - Purchase Details. FR02, FR04, FR06.
/// Reads the latest record from the database so edits show immediately.
class PurchaseDetailsScreen extends StatelessWidget {
  const PurchaseDetailsScreen({super.key, required this.purchase});
  final Purchase purchase;

  Future<void> _delete(BuildContext context, Purchase p) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete this purchase?',
      message: '${p.productName} and its receipt link will be removed. This cannot be undone.',
    );
    if (ok && context.mounted) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context); // back to the list
      await PurchaseStore.delete(p.id);
      await ImageService.deleteFile(p.receiptFile);
      messenger.showSnackBar(const SnackBar(content: Text('Purchase deleted')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([PurchaseStore.items, AppSettings.warningDays]),
      builder: (context, _) {
        final matches = PurchaseStore.items.value.where((x) => x.id == purchase.id);
        final p = matches.isEmpty ? purchase : matches.first;
        return _body(context, p);
      },
    );
  }

  Widget _body(BuildContext context, Purchase p) {
    final white = TextButton.styleFrom(foregroundColor: Colors.white, minimumSize: const Size(48, 48));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Purchase Details'),
        actions: [
          TextButton(style: white, onPressed: () => AppNav.toAddEdit(context, purchase: p), child: const Text('Edit')),
          TextButton(style: white, onPressed: () => _delete(context, p), child: const Text('Delete')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.m),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.productName, style: AppText.title),
                    Text(p.shopName, style: AppText.caption),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              StatusPill(status: p.status),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          InfoCard(
            child: Column(
              children: [
                InfoRow(label: 'Price', value: formatPrice(p.price)),
                InfoRow(label: 'Purchased', value: formatDate(p.purchaseDate)),
                InfoRow(label: 'Replacement', value: p.replacementDays > 0 ? '${p.replacementDays} days' : 'Not offered'),
                InfoRow(label: 'Warranty', value: p.warrantyMonths > 0 ? '${p.warrantyMonths} months' : 'Not offered'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _DeadlineBox(title: 'Replacement ends', period: p.replacement)),
              const SizedBox(width: AppSpacing.s),
              Expanded(child: _DeadlineBox(title: 'Warranty ends', period: p.warranty)),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          InfoCard(
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 48,
                    height: 56,
                    child: ColoredBox(
                      color: AppColors.thumbBg,
                      child: ReceiptImage(path: p.receiptFile, iconSize: 24),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.hasReceipt ? 'Receipt attached' : 'No receipt attached', style: AppText.bodyBold),
                      Text(p.hasReceipt ? 'Photo saved on this device' : 'Edit this purchase to add a photo.',
                          style: AppText.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          AppButton(
            label: 'View Receipt',
            type: AppButtonType.secondary,
            onPressed: p.hasReceipt ? () => AppNav.toReceipt(context, p, fromDetails: true) : null,
          ),
          const SizedBox(height: AppSpacing.s),
          AppButton(label: 'Open Claim Pack', onPressed: () => AppNav.toClaimPack(context, p)),
          const SizedBox(height: AppSpacing.s),
          AppButton(
              label: 'Delete purchase',
              type: AppButtonType.destructiveText,
              onPressed: () => _delete(context, p)),
        ],
      ),
    );
  }
}

class _DeadlineBox extends StatelessWidget {
  const _DeadlineBox({required this.title, required this.period});
  final String title;
  final Period? period;

  @override
  Widget build(BuildContext context) {
    final per = period;
    final (fg, bg) = per == null ? (AppColors.grey, AppColors.thumbBg) : statusColors(per.status);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: fg),
        borderRadius: BorderRadius.circular(AppSizes.radius),
      ),
      child: Column(
        children: [
          Text(title, style: AppText.caption.copyWith(color: fg), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(per == null ? 'Not offered' : formatDate(per.end),
              textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: fg)),
          const SizedBox(height: 2),
          Text(per == null ? '-' : daysLeftText(per.daysLeft),
              textAlign: TextAlign.center, style: AppText.caption.copyWith(color: fg, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}