// lib/services/profit_calculator.dart
import '../models/product.dart';

class ProfitCalculator {
  /// Calculates total profit based on a list of sold items.
  /// Profit = (Selling Price - Cost Price) * Units Sold
  static double calculateTotalProfit(List<Map<String, dynamic>> salesData) {
    double total = 0.0;
    for (var sale in salesData) {
      double profitPerUnit = sale['sellingPrice'] - sale['costPrice'];
      total += profitPerUnit * sale['unitsSold'];
    }
    return total;
  }

  /// Calculates the profit margin percentage for a specific product.
  static double getMarginPercentage(Product product) {
    if (product.sellingPrice == 0) return 0.0;
    return ((product.sellingPrice - product.costPrice) / product.sellingPrice) * 100;
  }
}