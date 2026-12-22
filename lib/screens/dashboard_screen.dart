import 'package:flutter/material.dart';
import '../data/app_settings.dart';
import '../data/purchase_store.dart';
import '../models/purchase.dart';
import '../navigation/app_nav.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/purchase_card.dart';
import '../widgets/status_pill.dart';

/// Screen 1 - Dashboard (start screen). FR11, FR01.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WarrantyVault')),
      body: ListenableBuilder(
        listenable: Listenable.merge([PurchaseStore.items, AppSettings.warningDays]),
        builder: (context, _) {
          final all = PurchaseStore.items.value;
          int count(PurchaseStatus s) => all.where((p) => p.status == s).length;
          final recent = ([...all]..sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate)))
              .take(2)
              .toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.m),
            children: [
              const Text('Welcome back', style: AppText.title),
              const Text('Your purchase protection at a glance', style: AppText.caption),
              const SizedBox(height: AppSpacing.m),
              Row(
                children: [
                  Expanded(child: _CountTile(status: PurchaseStatus.active, count: count(PurchaseStatus.active))),
                  const SizedBox(width: AppSpacing.s),
                  Expanded(child: _CountTile(status: PurchaseStatus.endingSoon, count: count(PurchaseStatus.endingSoon))),
                  const SizedBox(width: AppSpacing.s),
                  Expanded(child: _CountTile(status: PurchaseStatus.expired, count: count(PurchaseStatus.expired))),
                ],
              ),
              const SizedBox(height: AppSpacing.m),
              AppButton(label: '+ Add Purchase', onPressed: () => AppNav.toAddEdit(context)),
              const SizedBox(height: AppSpacing.l),
              const Text('Recent purchases', style: AppText.section),
              const SizedBox(height: AppSpacing.s),
              if (recent.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.m),
                  child: Text('No purchases yet. Tap + to add your first one.', style: AppText.caption),
                ),
              for (final p in recent)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s),
                  child: PurchaseCard(purchase: p, onTap: () => AppNav.toDetails(context, p)),
                ),
              Center(
                child: TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => AppNav.tabIndex.value = 1,
                  child: const Text('View all purchases  >', style: TextStyle(fontWeight: FontWeight.w500)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({required this.status, required this.count});
  final PurchaseStatus status;
  final int count;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = statusColors(status);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m, horizontal: 4),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: fg),
        borderRadius: BorderRadius.circular(AppSizes.radius),
      ),
      child: Column(
        children: [
          Text('$count', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: fg)),
          const SizedBox(height: 2),
          Text(status.label,
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(color: fg, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}