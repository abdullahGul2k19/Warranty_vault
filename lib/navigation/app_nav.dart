import 'package:flutter/material.dart';
import '../models/purchase.dart';
import '../screens/add_edit_purchase_screen.dart';
import '../screens/claim_pack_screen.dart';
import '../screens/purchase_details_screen.dart';
import '../screens/receipt_viewer_screen.dart';

/// All navigation in one place. Tabs use [tabIndex]; screens 3, 4, 6 and the
/// full-size receipt are pushed on top of the tabs (stack navigation).
class AppNav {
  static final ValueNotifier<int> tabIndex = ValueNotifier<int>(0);

  static Future<void> toAddEdit(BuildContext c, {Purchase? purchase}) =>
      Navigator.of(c).push<void>(MaterialPageRoute<void>(builder: (_) => AddEditPurchaseScreen(purchase: purchase)));

  static Future<void> toDetails(BuildContext c, Purchase p) =>
      Navigator.of(c).push<void>(MaterialPageRoute<void>(builder: (_) => PurchaseDetailsScreen(purchase: p)));

  static Future<void> toClaimPack(BuildContext c, Purchase p) =>
      Navigator.of(c).push<void>(MaterialPageRoute<void>(builder: (_) => ClaimPackScreen(purchase: p)));

  static Future<void> toReceipt(BuildContext c, Purchase p, {bool fromDetails = false}) =>
      Navigator.of(c).push<void>(
          MaterialPageRoute<void>(builder: (_) => ReceiptViewerScreen(purchase: p, fromDetails: fromDetails)));
}
