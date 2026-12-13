import 'package:flutter/material.dart';
import '../models/purchase.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import 'purchase_details_screen.dart';

/// Screen 5b - full-size receipt with pinch-to-zoom (placeholder image).
class ReceiptViewerScreen extends StatelessWidget {
  const ReceiptViewerScreen({super.key, required this.purchase, this.fromDetails = false});
  final Purchase purchase;
  final bool fromDetails;

  void _goToPurchase(BuildContext context) {
    if (fromDetails) {
      Navigator.pop(context);
    } else {
      Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => PurchaseDetailsScreen(purchase: purchase)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = purchase;
    return Scaffold(
      backgroundColor: AppColors.viewerBg,
      appBar: AppBar(backgroundColor: AppColors.viewerBg, title: Text(p.productName)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.all(AppSpacing.m),
                    constraints: const BoxConstraints(maxWidth: 360),
                    padding: const EdgeInsets.all(AppSpacing.l),
                    color: AppColors.paper,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(p.shopName.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: AppText.section.copyWith(fontWeight: FontWeight.w700)),
                        const Text('Main Market', style: AppText.caption),
                        const Divider(height: AppSpacing.l),
                        Row(
                          children: [
                            Expanded(child: Text(p.productName, style: AppText.body)),
                            Text(formatPrice(p.price), style: AppText.body),
                          ],
                        ),
                        const Divider(height: AppSpacing.l),
                        Row(
                          children: [
                            const Expanded(child: Text('TOTAL', style: AppText.bodyBold)),
                            Text(formatPrice(p.price), style: AppText.bodyBold),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.m),
                        Text(formatDate(p.purchaseDate), style: AppText.caption),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(AppSpacing.s),
              child: Text('Pinch to zoom · drag to move', style: TextStyle(fontSize: 12, color: Colors.white70)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.m, 0, AppSpacing.m, AppSpacing.m),
              child: AppButton(label: 'Go to purchase', onPressed: () => _goToPurchase(context)),
            ),
          ],
        ),
      ),
    );
  }
}
