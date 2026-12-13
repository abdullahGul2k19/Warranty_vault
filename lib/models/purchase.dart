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

String formatPrice(double v) =>
    'Rs. ${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',')}';

String daysLeftText(int left) {
  if (left < 0) return 'Ended ${-left} ${-left == 1 ? 'day' : 'days'} ago';
  if (left == 0) return 'Ends today';
  return '$left ${left == 1 ? 'day' : 'days'} left';
}

/// Sample purchase record (dummy data only). Dates are calculated with the
/// rules from Assignment 1, section 3.4.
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
  });

  final int id;
  final String productName;
  final String shopName;
  final double price;
  final DateTime purchaseDate;
  final int replacementDays;
  final int warrantyMonths;
  final String? receiptFile;

  /// "Today" for the demo, so the sample data matches the wireframes.
  static final DateTime demoToday = DateTime(2026, 11, 2);

  bool get hasReceipt => receiptFile != null;

  static DateTime addMonths(DateTime d, int months) {
    final total = d.month - 1 + months;
    final y = d.year + total ~/ 12;
    final m = total % 12 + 1;
    final lastDay = DateTime(y, m + 1, 0).day;
    return DateTime(y, m, d.day > lastDay ? lastDay : d.day);
  }

  static Period makePeriod(DateTime end) {
    final left = DateTime(end.year, end.month, end.day)
        .difference(DateTime(demoToday.year, demoToday.month, demoToday.day))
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
