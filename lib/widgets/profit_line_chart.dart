import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/stock_movement.dart';

class ProfitLineChart extends StatelessWidget {
  final List<StockMovement> movements;

  const ProfitLineChart({super.key, required this.movements});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.7, // Good for both mobile and tablets
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: true), // Customize these for days
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: _generateSpots(),
              isCurved: true,
              color: Theme.of(context).colorScheme.primary,
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Logic to convert stock movements into chart coordinates (x, y)
  List<FlSpot> _generateSpots() {
    // This sorts and groups profit by day for the chart
    // Simplified: x = day index, y = profit amount
    return movements.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.realizedProfit);
    }).toList();
  }
}