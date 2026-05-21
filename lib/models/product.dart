// lib/models/product.dart
class Product {
  final String id;
  final String name;
  final String category;
  final int quantity;
  final double costPrice;    // Price paid to supplier
  final double sellingPrice; // Price charged to customers
  final DateTime lastUpdated;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.costPrice,
    required this.sellingPrice,
    required this.lastUpdated,
  });

  // Calculate potential profit for current stock
  double get potentialProfit => (sellingPrice - costPrice) * quantity;

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'quantity': quantity,
      'costPrice': costPrice,
      'sellingPrice': sellingPrice,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }
}