import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../data/image_service.dart';
import '../data/purchase_store.dart';
import '../models/purchase.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/labeled_field.dart';
import '../widgets/receipt_image.dart';

/// Screen 3 - Add / Edit Purchase. FR01, FR03, FR05, FR06.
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
  String? _receiptPath;
  Map<String, String> _errors = {};
  bool _saving = false;

  bool get _isEdit => widget.purchase != null;

  @override
  void initState() {
    super.initState();
    final p = widget.purchase;
    _product = TextEditingController(text: p?.productName ?? '');
    _shop = TextEditingController(text: p?.shopName ?? '');
    _price = TextEditingController(text: p == null ? '' : _priceText(p.price));
    _replacement = TextEditingController(text: p == null ? '' : '${p.replacementDays}');
    _warranty = TextEditingController(text: p == null ? '' : '${p.warrantyMonths}');
    _date = p?.purchaseDate ?? Purchase.demoToday;
    _dateText = TextEditingController(text: formatDate(_date));
    _receiptPath = p?.receiptFile;
  }

  @override
  void dispose() {
    for (final c in [_product, _shop, _price, _replacement, _warranty, _dateText]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Keeps decimals (for example 2999.5) so editing never changes the price.
  String _priceText(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  int? _intOrNull(String t) => t.trim().isEmpty ? 0 : int.tryParse(t.trim());

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(today) ? today : _date,
      firstDate: DateTime(2015),
      lastDate: today,
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateText.text = formatDate(picked);
      });
    }
  }

  /// FR05: camera or gallery. Denied permission or any failure shows a
  /// message instead of crashing.
  Future<void> _pick(ImageSource source) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final saved = await ImageService.pickAndSave(source);
      if (saved != null && mounted) setState(() => _receiptPath = saved);
    } on PlatformException catch (e) {
      final denied = e.code.contains('denied');
      messenger.showSnackBar(SnackBar(
        content: Text(denied
            ? 'Permission denied. Allow access in phone settings, or use the other option.'
            : 'Could not get the photo. Please try again.'),
      ));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not get the photo. Please try again.')),
      );
    }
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
    setState(() => _saving = true);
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
        receiptFile: _receiptPath,
        createdAt: widget.purchase?.createdAt,
      ));
      final old = widget.purchase?.receiptFile;
      if (old != null && old != _receiptPath) await ImageService.deleteFile(old);
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text(_isEdit ? 'Changes saved' : 'Purchase saved')),
      );
    } catch (_) {
      if (mounted) setState(() => _saving = false);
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
              Expanded(
                  child: AppButton(
                      label: 'Camera',
                      type: AppButtonType.secondary,
                      onPressed: () => _pick(ImageSource.camera))),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                  child: AppButton(
                      label: 'Gallery',
                      type: AppButtonType.secondary,
                      onPressed: () => _pick(ImageSource.gallery))),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
          Container(
            height: 160,
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.thumbBg,
              borderRadius: BorderRadius.circular(AppSizes.radius),
              border: Border.all(color: AppColors.border),
            ),
            child: _receiptPath == null
                ? const Text('No photo attached (optional)', style: AppText.caption)
                : SizedBox.expand(child: ReceiptImage(path: _receiptPath, fit: BoxFit.contain)),
          ),
          if (_receiptPath != null)
            AppButton(
              label: 'Remove photo',
              type: AppButtonType.destructiveText,
              onPressed: () => setState(() => _receiptPath = null),
            ),
          const SizedBox(height: AppSpacing.l),
          AppButton(
            label: _saving ? 'Saving...' : (_isEdit ? 'Save Changes' : 'Save Purchase'),
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}