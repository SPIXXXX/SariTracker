// lib/models/stock_movement.dart
class StockMovement {
  final String id;
  final String productId;
  final int quantityChange; // Negative for sales, positive for restocks
  final double costPriceAtTime;
  final double sellingPriceAtTime;
  final DateTime timestamp;

  StockMovement({
    required this.id,
    required this.productId,
    required this.quantityChange,
    required this.costPriceAtTime,
    required this.sellingPriceAtTime,
    required this.timestamp,
  });

  // Profit is only realized on sales (negative quantityChange)
  double get realizedProfit {
    if (quantityChange >= 0) return 0.0;
    return (sellingPriceAtTime - costPriceAtTime) * quantityChange.abs();
  }
}