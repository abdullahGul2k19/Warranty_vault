import '../models/purchase.dart';

final List<Purchase> dummyPurchases = [
  Purchase(id: 1, productName: 'Wireless Earbuds', shopName: 'ABC Electronics', price: 3000,
      purchaseDate: DateTime(2026, 10, 28), replacementDays: 7, warrantyMonths: 3, receiptFile: 'receipt_0012.jpg'),
  Purchase(id: 2, productName: 'Laptop Charger', shopName: 'TechZone Computers', price: 4500,
      purchaseDate: DateTime(2026, 10, 10), replacementDays: 14, warrantyMonths: 6, receiptFile: 'receipt_0011.jpg'),
  Purchase(id: 3, productName: 'Power Bank', shopName: 'Sky Mobiles', price: 2200,
      purchaseDate: DateTime(2026, 10, 15), replacementDays: 7, warrantyMonths: 12, receiptFile: 'receipt_0010.jpg'),
  Purchase(id: 4, productName: 'Phone Case', shopName: 'Mobile Hub', price: 800,
      purchaseDate: DateTime(2026, 9, 2), replacementDays: 7, warrantyMonths: 0, receiptFile: 'receipt_0009.jpg'),
  Purchase(id: 5, productName: 'Bluetooth Speaker', shopName: 'Gadget Point', price: 6500,
      purchaseDate: DateTime(2026, 10, 29), replacementDays: 7, warrantyMonths: 0),
  Purchase(id: 6, productName: 'Smart Watch', shopName: 'Time Zone', price: 9800,
      purchaseDate: DateTime(2026, 8, 12), replacementDays: 7, warrantyMonths: 1),
  Purchase(id: 7, productName: 'Wireless Mouse', shopName: 'TechZone Computers', price: 1500,
      purchaseDate: DateTime(2026, 10, 25), replacementDays: 10, warrantyMonths: 0),
];
