import 'package:flutter/material.dart';
import '../models/stock_movement.dart';
import '../services/finance_service.dart';
import '../widgets/profit_line_chart.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DateTimeRange? _selectedRange;
  List<StockMovement> movements = []; // This would come from your Firebase stream

  // --- Step 3: Date Picker Logic ---
  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      initialDateRange: _selectedRange,
    );

    if (picked != null) {
      setState(() => _selectedRange = picked);
    }
  }

  // --- Step 4: Dashboard UI ---
  @override
  Widget build(BuildContext context) {
    final profit = FinanceService.calculatePeriodProfit(movements, _selectedRange);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SariTrack Analytics'), // 
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: () => _selectDateRange(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildProfitCard(profit),
              const SizedBox(height: 24),
              Text(
                "Profit Trend",
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              // Our new Chart Widget
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: ProfitLineChart(movements: movements),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfitCard(double profit) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: ListTile(
        title: const Text("Realized Profit"),
        subtitle: Text(_selectedRange == null ? "Select a range" : "Filtered result"),
        trailing: Text(
          "₱${profit.toStringAsFixed(2)}",
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}