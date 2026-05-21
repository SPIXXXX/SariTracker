import '../models/stock_movement.dart';
import 'package:flutter/material.dart';

class FinanceService {
  /// Filters movements and calculates profit for a specific range
  static double calculatePeriodProfit(
    List<StockMovement> allMovements, 
    DateTimeRange? range,
  ) {
    if (range == null) return 0.0;

    return allMovements
        .where((m) => 
            m.timestamp.isAfter(range.start) && 
            m.timestamp.isBefore(range.end.add(const Duration(days: 1))))
        .fold(0.0, (sum, m) => sum + m.realizedProfit);
  }
}