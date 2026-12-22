import 'package:flutter/material.dart';
import '../data/purchase_store.dart';
import '../models/purchase.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/labeled_field.dart';

/// Screen 3 - Add / Edit Purchase. FR01, FR03, FR05, FR06.
/// Validates the form and saves to the SQLite database.
class AddEditPurchaseScreen extends StatefulWidget {
  const AddEditPurchaseScreen({super.key, this.purchase});
  final Purchase? purchase; // null = add, otherwise edit

  @override
  State<AddEditPurchaseScreen> createState() => _AddEditPurchaseScreenState();
}

class _AddEditPurchaseScreenState extends State<AddEditPurchaseScreen> {
  late final TextEditingController _product;
  late final TextEditingController _shop;
  late final TextEditingController _price;
  late final TextEditingController _replacement;
  late final TextEditingController _warranty;
  late final TextEditingController _dateText;
  late DateTime _date;
  String? _receiptName;
  Map<String, String> _errors = {};
  bool _saving = false;

  bool get _isEdit => widget.purchase != null;

  @override
  void initState() {
    super.initState();
    final p = widget.purchase;
    _product = TextEditingController(text: p?.productName ?? '');
    _shop = TextEditingController(text: p?.shopName ?? '');
    _price = TextEditingController(text: p == null ? '' : p.price.toStringAsFixed(0));
    _replacement = TextEditingController(text: p == null ? '' : '${p.replacementDays}');
    _warranty = TextEditingController(text: p == null ? '' : '${p.warrantyMonths}');
    _date = p?.purchaseDate ?? Purchase.demoToday;
    _dateText = TextEditingController(text: formatDate(_date));
    _receiptName = p?.receiptFile;
  }

  @override
  void dispose() {
    for (final c in [_product, _shop, _price, _replacement, _warranty, _dateText]) {
      c.dispose();
    }
    super.dispose();
  }

  int? _intOrNull(String t) => t.trim().isEmpty ? 0 : int.tryParse(t.trim());

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2015),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateText.text = formatDate(picked);
      });
    }
  }

  // Temporary placeholder. Real camera/gallery comes in the next step.
  void _fakePick(String source) {
    setState(() => _receiptName = 'receipt_sample.jpg');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sample image attached ($source). Real camera/gallery coming soon.')),
    );
  }

  /// Rules from Assignment 1, NFR04.
  bool _validate() {
    final e = <String, String>{};
    if (_product.text.trim().isEmpty) e['product'] = 'Product name is required';
    if (_shop.text.trim().isEmpty) e['shop'] = 'Shop name is required';
    final price = double.tryParse(_price.text.trim());
    if (price == null || price < 0) e['price'] = 'Enter a price of 0 or more';
    final rd = _intOrNull(_replacement.text);
    final wm = _intOrNull(_warranty.text);
    if (rd == null || rd < 0 || rd > 365) e['replacement'] = 'Enter 0 to 365 days';
    if (wm == null || wm < 0 || wm > 120) e['warranty'] = 'Enter 0 to 120 months';
    if (e['replacement'] == null && e['warranty'] == null && (rd ?? 0) == 0 && (wm ?? 0) == 0) {
      e['terms'] = 'Enter at least one term above 0 (replacement days or warranty months)';
    }
    if (_date.isAfter(DateTime.now())) e['date'] = 'Purchase date cannot be in the future';
    setState(() => _errors = e);
    return e.isEmpty;
  }

  Future<void> _save() async {
    if (_saving || !_validate()) return;
    _saving = true;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await PurchaseStore.save(Purchase(
        id: widget.purchase?.id ?? 0,
        productName: _product.text.trim(),
        shopName: _shop.text.trim(),
        price: double.parse(_price.text.trim()),
        purchaseDate: _date,
        replacementDays: _intOrNull(_replacement.text)!,
        warrantyMonths: _intOrNull(_warranty.text)!,
        receiptFile: widget.purchase?.receiptFile, // real photo path comes in the camera step
        createdAt: widget.purchase?.createdAt,
      ));
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text(_isEdit ? 'Changes saved' : 'Purchase saved')),
      );
    } catch (_) {
      _saving = false;
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save. Please try again.')),
      );
    }
  }

  Widget _preview() {
    final rd = _intOrNull(_replacement.text) ?? 0;
    final wm = _intOrNull(_warranty.text) ?? 0;
    final lines = <String>[];
    if (rd > 0 && rd <= 365) {
      final p = Purchase.makePeriod(DateTime(_date.year, _date.month, _date.day + rd));
      lines.add('Replacement ends: ${formatDate(p.end)} (${daysLeftText(p.daysLeft)})');
    }
    if (wm > 0 && wm <= 120) {
      final p = Purchase.makePeriod(Purchase.addMonths(_date, wm));
      lines.add('Warranty ends: ${formatDate(p.end)} (${daysLeftText(p.daysLeft)})');
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.activeBg,
        border: Border.all(color: AppColors.teal),
        borderRadius: BorderRadius.circular(AppSizes.radius),
      ),
      child: lines.isEmpty
          ? Text('Enter replacement days or warranty months to preview the end dates.',
          style: AppText.caption.copyWith(color: AppColors.activeText))
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final l in lines)
            Text(l, style: AppText.bodyBold.copyWith(color: AppColors.activeText, fontSize: 13)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.m);
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Purchase' : 'Add Purchase')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.m),
        children: [
          LabeledField(label: 'Product name *', controller: _product, errorText: _errors['product']),
          gap,
          LabeledField(label: 'Shop name *', controller: _shop, errorText: _errors['shop']),
          gap,
          LabeledField(
              label: 'Price (PKR) *',
              controller: _price,
              keyboardType: TextInputType.number,
              errorText: _errors['price']),
          gap,
          LabeledField(
            label: 'Purchase date *',
            controller: _dateText,
            readOnly: true,
            onTap: _pickDate,
            errorText: _errors['date'],
            suffixIcon: const Icon(Icons.calendar_today_outlined),
          ),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: LabeledField(
                  label: 'Replacement days',
                  controller: _replacement,
                  keyboardType: TextInputType.number,
                  errorText: _errors['replacement'],
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: LabeledField(
                  label: 'Warranty months',
                  controller: _warranty,
                  keyboardType: TextInputType.number,
                  errorText: _errors['warranty'],
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          if (_errors['terms'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(_errors['terms']!, style: AppText.caption.copyWith(color: AppColors.expiredText)),
            ),
          gap,
          _preview(),
          gap,
          Text('Receipt / warranty card', style: AppText.caption.copyWith(color: AppColors.navy)),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: AppButton(label: 'Camera', type: AppButtonType.secondary, onPressed: () => _fakePick('camera'))),
              const SizedBox(width: AppSpacing.s),
              Expanded(child: AppButton(label: 'Gallery', type: AppButtonType.secondary, onPressed: () => _fakePick('gallery'))),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
          Container(
            height: 96,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.thumbBg,
              borderRadius: BorderRadius.circular(AppSizes.radius),
              border: Border.all(color: AppColors.border),
            ),
            child: _receiptName == null
                ? const Text('No photo attached (optional)', style: AppText.caption)
                : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.image_outlined, color: AppColors.grey),
                const SizedBox(width: AppSpacing.s),
                Text(_receiptName!, style: AppText.body),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          AppButton(label: _isEdit ? 'Save Changes' : 'Save Purchase', onPressed: _save),
        ],
      ),
    );
  }
}