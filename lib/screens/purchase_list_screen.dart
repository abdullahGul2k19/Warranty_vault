import 'package:flutter/material.dart';
import '../data/app_settings.dart';
import '../data/dummy_data.dart';
import '../models/purchase.dart';
import '../navigation/app_nav.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/purchase_card.dart';

/// Screen 2 - Purchase List with search and status filter. FR02, FR09, FR10.
class PurchaseListScreen extends StatefulWidget {
  const PurchaseListScreen({super.key});

  @override
  State<PurchaseListScreen> createState() => _PurchaseListScreenState();
}

class _PurchaseListScreenState extends State<PurchaseListScreen> {
  final _search = TextEditingController();
  PurchaseStatus? _filter; // null = All

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Widget _chip(String label, PurchaseStatus? value) {
    final selected = _filter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.teal,
      side: const BorderSide(color: AppColors.teal),
      labelStyle: TextStyle(
          fontSize: 13, fontWeight: FontWeight.w500, color: selected ? Colors.white : AppColors.teal),
      onSelected: (_) => setState(() => _filter = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Purchases')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add purchase',
        onPressed: () => AppNav.toAddEdit(context),
        child: const Icon(Icons.add),
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: AppSettings.warningDays,
        builder: (context, _, __) {
          final q = _search.text.trim().toLowerCase();
          final items = dummyPurchases.where((p) {
            final matchesText = q.isEmpty ||
                p.productName.toLowerCase().contains(q) ||
                p.shopName.toLowerCase().contains(q);
            final matchesStatus = _filter == null || p.status == _filter;
            return matchesText && matchesStatus;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.m),
                child: Column(
                  children: [
                    TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      style: AppText.body,
                      decoration: const InputDecoration(
                          hintText: 'Search product or shop', prefixIcon: Icon(Icons.search)),
                    ),
                    const SizedBox(height: AppSpacing.s),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: AppSpacing.s,
                        runSpacing: 0,
                        children: [
                          _chip('All', null),
                          _chip('Active', PurchaseStatus.active),
                          _chip('Ending soon', PurchaseStatus.endingSoon),
                          _chip('Expired', PurchaseStatus.expired),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? EmptyState(
                        icon: Icons.inventory_2_outlined,
                        title: 'No purchases found',
                        message: dummyPurchases.isEmpty
                            ? 'No purchases yet. Tap + to add your first one.'
                            : 'Try a different search or filter.')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.m, 0, AppSpacing.m, 88),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s),
                        itemBuilder: (context, i) =>
                            PurchaseCard(purchase: items[i], onTap: () => AppNav.toDetails(context, items[i])),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
