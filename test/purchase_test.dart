import 'package:flutter_test/flutter_test.dart';
import 'package:warrantyvault/models/purchase.dart';

Purchase make({
  int id = 0,
  int replacementDays = 0,
  int warrantyMonths = 0,
  DateTime? date,
  double price = 3000,
}) =>
    Purchase(
      id: id,
      productName: 'Wireless Earbuds',
      shopName: 'ABC Electronics',
      price: price,
      purchaseDate: date ?? DateTime(2026, 10, 28),
      replacementDays: replacementDays,
      warrantyMonths: warrantyMonths,
    );

DateTime today() {
  final t = Purchase.demoToday;
  return DateTime(t.year, t.month, t.day);
}

DateTime inDays(int n) {
  final t = today();
  return DateTime(t.year, t.month, t.day + n);
}

void main() {
  group('Warranty end date (calendar months)', () {
    test('uses the last day of a shorter month: 31 Aug + 6 months = 28 Feb', () {
      expect(Purchase.addMonths(DateTime(2026, 8, 31), 6), DateTime(2027, 2, 28));
    });

    test('handles a leap year: 31 Aug 2027 + 6 months = 29 Feb 2028', () {
      expect(Purchase.addMonths(DateTime(2027, 8, 31), 6), DateTime(2028, 2, 29));
    });

    test('crosses into the next year: 15 Nov + 3 months = 15 Feb', () {
      expect(Purchase.addMonths(DateTime(2026, 11, 15), 3), DateTime(2027, 2, 15));
    });
  });

  group('Status rules', () {
    test('an end date far away is Active', () {
      final p = Purchase.makePeriod(inDays(30));
      expect(p.daysLeft, 30);
      expect(p.status, PurchaseStatus.active);
    });

    test('threshold: 7 days left is Ending soon, 8 days left is Active', () {
      expect(Purchase.makePeriod(inDays(7)).status, PurchaseStatus.endingSoon);
      expect(Purchase.makePeriod(inDays(8)).status, PurchaseStatus.active);
    });

    test('ending today is Ending soon, ended yesterday is Expired', () {
      final todayPeriod = Purchase.makePeriod(inDays(0));
      expect(todayPeriod.daysLeft, 0);
      expect(todayPeriod.status, PurchaseStatus.endingSoon);
      final yesterday = Purchase.makePeriod(inDays(-1));
      expect(yesterday.daysLeft, -1);
      expect(yesterday.status, PurchaseStatus.expired);
    });

    test('record status follows the period that ends last', () {
      // Replacement (7 days) ended long ago, warranty (12 months) is still running.
      final p = make(date: inDays(-100), replacementDays: 7, warrantyMonths: 12);
      expect(p.replacement!.status, PurchaseStatus.expired);
      expect(p.status, PurchaseStatus.active);
    });

    test('record is Expired only when every offered period has ended', () {
      final p = make(date: inDays(-400), replacementDays: 7, warrantyMonths: 6);
      expect(p.status, PurchaseStatus.expired);
    });

    test('a period of 0 is treated as not offered', () {
      final p = make(replacementDays: 0, warrantyMonths: 12);
      expect(p.replacement, isNull);
      expect(p.warranty, isNotNull);
      final q = make(replacementDays: 7, warrantyMonths: 0);
      expect(q.warranty, isNull);
    });
  });

  group('Database mapping', () {
    test('toMap and fromMap keep every field', () {
      final original = make(id: 5, replacementDays: 7, warrantyMonths: 12, price: 2999.5, date: DateTime(2026, 12, 30));
      final copy = Purchase.fromMap(original.toMap());
      expect(copy.id, 5);
      expect(copy.productName, 'Wireless Earbuds');
      expect(copy.shopName, 'ABC Electronics');
      expect(copy.price, 2999.5);
      expect(copy.purchaseDate, DateTime(2026, 12, 30));
      expect(copy.replacementDays, 7);
      expect(copy.warrantyMonths, 12);
      expect(copy.receiptFile, isNull);
    });

    test('a new record (id 0) leaves out the id so SQLite can assign one', () {
      expect(make().toMap().containsKey('purchase_id'), isFalse);
    });
  });

  group('Formatting', () {
    test('formatPrice adds commas and keeps decimals', () {
      expect(formatPrice(3000), 'Rs. 3,000');
      expect(formatPrice(2999.5), 'Rs. 2,999.50');
      expect(formatPrice(0), 'Rs. 0');
      expect(formatPrice(1234567), 'Rs. 1,234,567');
    });

    test('daysLeftText words for future, today and past', () {
      expect(daysLeftText(5), '5 days left');
      expect(daysLeftText(1), '1 day left');
      expect(daysLeftText(0), 'Ends today');
      expect(daysLeftText(-1), 'Ended 1 day ago');
      expect(daysLeftText(-3), 'Ended 3 days ago');
    });

    test('formatDate gives day, short month and year', () {
      expect(formatDate(DateTime(2026, 11, 4)), '4 Nov 2026');
    });
  });
}
