import '../data/app_settings.dart';

enum PurchaseStatus { active, endingSoon, expired }

extension PurchaseStatusX on PurchaseStatus {
  String get label {
    switch (this) {
      case PurchaseStatus.active:
        return 'Active';
      case PurchaseStatus.endingSoon:
        return 'Ending soon';
      case PurchaseStatus.expired:
        return 'Expired';
    }
  }
}

class Period {
  const Period(this.end, this.daysLeft, this.status);
  final DateTime end;
  final int daysLeft;
  final PurchaseStatus status;
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

String formatPrice(double v) {
  final parts = v.toStringAsFixed(2).split('.');
  final whole = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
  return parts[1] == '00' ? 'Rs. $whole' : 'Rs. $whole.${parts[1]}';
}

String daysLeftText(int left) {
  if (left < 0) return 'Ended ${-left} ${-left == 1 ? 'day' : 'days'} ago';
  if (left == 0) return 'Ends today';
  return '$left ${left == 1 ? 'day' : 'days'} left';
}

/// One purchase record. Date rules are from Assignment 1, section 3.4.
class Purchase {
  Purchase({
    required this.id,
    required this.productName,
    required this.shopName,
    required this.price,
    required this.purchaseDate,
    required this.replacementDays,
    required this.warrantyMonths,
    this.receiptFile,
    this.createdAt,
  });

  final int id; // 0 = not saved yet
  final String productName;
  final String shopName;
  final double price;
  final DateTime purchaseDate;
  final int replacementDays;
  final int warrantyMonths;
  final String? receiptFile;
  final DateTime? createdAt;

  Map<String, Object?> toMap() => {
    if (id != 0) 'purchase_id': id,
    'product_name': productName,
    'shop_name': shopName,
    'price': price,
    'purchase_date': purchaseDate.toIso8601String().substring(0, 10),
    'replacement_days': replacementDays,
    'warranty_months': warrantyMonths,
    'receipt_image_path': receiptFile,
    'created_at': (createdAt ?? DateTime.now()).toIso8601String(),
  };

  factory Purchase.fromMap(Map<String, Object?> m) => Purchase(
    id: m['purchase_id'] as int,
    productName: m['product_name'] as String,
    shopName: m['shop_name'] as String,
    price: (m['price'] as num).toDouble(),
    purchaseDate: DateTime.parse(m['purchase_date'] as String),
    replacementDays: m['replacement_days'] as int,
    warrantyMonths: m['warranty_months'] as int,
    receiptFile: m['receipt_image_path'] as String?,
    createdAt: DateTime.parse(m['created_at'] as String),
  );

  /// Still the demo date; replaced with the real date in a later step.
  static DateTime get demoToday => DateTime.now();

  bool get hasReceipt => receiptFile != null;

  static DateTime addMonths(DateTime d, int months) {
    final total = d.month - 1 + months;
    final y = d.year + total ~/ 12;
    final m = total % 12 + 1;
    final lastDay = DateTime(y, m + 1, 0).day;
    return DateTime(y, m, d.day > lastDay ? lastDay : d.day);
  }

  static Period makePeriod(DateTime end) {
    final left = DateTime.utc(end.year, end.month, end.day)
        .difference(DateTime.utc(demoToday.year, demoToday.month, demoToday.day))
        .inDays;
    final PurchaseStatus st = left < 0
        ? PurchaseStatus.expired
        : left <= AppSettings.warningDays.value
        ? PurchaseStatus.endingSoon
        : PurchaseStatus.active;
    return Period(end, left, st);
  }

  Period? get replacement => replacementDays > 0
      ? makePeriod(DateTime(purchaseDate.year, purchaseDate.month, purchaseDate.day + replacementDays))
      : null;

  Period? get warranty => warrantyMonths > 0 ? makePeriod(addMonths(purchaseDate, warrantyMonths)) : null;

  /// Record status follows the period with the latest end date.
  PurchaseStatus get status {
    final list = [replacement, warranty].whereType<Period>().toList();
    if (list.isEmpty) return PurchaseStatus.expired;
    list.sort((a, b) => a.end.compareTo(b.end));
    return list.last.status;
  }
}