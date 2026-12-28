import 'package:flutter/material.dart';
import '../data/purchase_store.dart';
import '../models/purchase.dart';
import '../navigation/app_nav.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/receipt_image.dart';

/// Screen 5 - Receipt Vault (thumbnail grid). FR08.
class ReceiptVaultScreen extends StatelessWidget {
  const ReceiptVaultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Receipt Vault')),
      body: ListenableBuilder(
        listenable: PurchaseStore.items,
        builder: (context, _) {
          final receipts = PurchaseStore.items.value.where((p) => p.hasReceipt).toList();
          if (receipts.isEmpty) {
            return const EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No receipts yet',
                message: 'Attach a photo when you add a purchase and it will appear here.');
          }
          return LayoutBuilder(
            builder: (context, box) {
              final columns = box.maxWidth > 600 ? 3 : 2; // small and large screens
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.m, AppSpacing.m, AppSpacing.s),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('${receipts.length} receipts saved', style: AppText.section),
                    ),
                  ),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(AppSpacing.m),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: AppSpacing.m,
                        mainAxisSpacing: AppSpacing.m,
                        mainAxisExtent: 200,
                      ),
                      itemCount: receipts.length,
                      itemBuilder: (context, i) => _ReceiptTile(purchase: receipts[i]),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.s),
                    child: Text('Tap a receipt for full-size view', style: AppText.caption),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _ReceiptTile extends StatelessWidget {
  const _ReceiptTile({required this.purchase});
  final Purchase purchase;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radius),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: () => AppNav.toReceipt(context, purchase),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(color: AppColors.thumbBg, borderRadius: BorderRadius.circular(8)),
                  child: ReceiptImage(path: purchase.receiptFile),
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              Text(purchase.productName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodyBold),
              Text(formatDate(purchase.purchaseDate), style: AppText.caption),
            ],
          ),
        ),
      ),
    );
  }
}