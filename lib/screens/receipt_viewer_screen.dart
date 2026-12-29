import 'package:flutter/material.dart';
import '../models/purchase.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/receipt_image.dart';
import 'purchase_details_screen.dart';

/// Screen 5b - full-size receipt photo with pinch-to-zoom.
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
                  child: ReceiptImage(path: p.receiptFile, fit: BoxFit.contain, iconSize: 80),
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