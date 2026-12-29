import 'package:flutter/material.dart';
import '../data/app_settings.dart';
import '../data/purchase_store.dart';
import '../theme/app_theme.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/info_row.dart';

/// Screen 7 - Settings. FR12. The threshold is saved in the database.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Widget _heading(String t) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.m, bottom: AppSpacing.s),
    child: Text(t, style: AppText.caption.copyWith(fontWeight: FontWeight.w500)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
        children: [
          _heading('DEADLINE STATUS'),
          InfoCard(
            child: ValueListenableBuilder<int>(
              valueListenable: AppSettings.warningDays,
              builder: (context, days, _) => Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ending-soon warning', style: AppText.bodyBold),
                        Text('Amber status below this many days', style: AppText.caption),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Decrease',
                    icon: const Icon(Icons.remove),
                    onPressed: days > 1 ? () => AppSettings.setWarningDays(days - 1) : null,
                  ),
                  Text('$days d', style: AppText.bodyBold),
                  IconButton(
                    tooltip: 'Increase',
                    icon: const Icon(Icons.add),
                    onPressed: days < 30 ? () => AppSettings.setWarningDays(days + 1) : null,
                  ),
                ],
              ),
            ),
          ),
          _heading('DISPLAY'),
          InfoCard(
            child: InkWell(
              onTap: () => ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('Date format options come in a later assignment'))),
              child: const SizedBox(
                height: AppSizes.minTouch,
                child: Row(
                  children: [
                    Expanded(child: Text('Date format', style: AppText.bodyBold)),
                    Text('28 Oct 2026', style: TextStyle(fontSize: 15, color: AppColors.teal)),
                    Icon(Icons.chevron_right, color: AppColors.teal),
                  ],
                ),
              ),
            ),
          ),
          _heading('ABOUT'),
          const InfoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('WarrantyVault  v1.0', style: AppText.bodyBold),
                Text('MAD Assignment project (Android)', style: AppText.caption),
                Divider(height: AppSpacing.l),
                Text('Privacy', style: AppText.bodyBold),
                Text('All data stays on this device. No account needed.', style: AppText.caption),
              ],
            ),
          ),
          _heading('DATA'),
          InfoCard(
            child: InkWell(
              onTap: () async {
                final ok = await showConfirmDialog(
                  context,
                  title: 'Delete all data?',
                  message: 'All purchases and receipts will be removed from this device. This cannot be undone.',
                  confirmLabel: 'Delete all',
                );
                if (ok && context.mounted) {
                  final messenger = ScaffoldMessenger.of(context);
                  await PurchaseStore.deleteAll();
                  messenger.showSnackBar(const SnackBar(content: Text('All data deleted')));
                }
              },
              child: const SizedBox(
                height: AppSizes.minTouch,
                width: double.infinity,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Delete all data',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.expiredText)),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.l),
        ],
      ),
    );
  }
}