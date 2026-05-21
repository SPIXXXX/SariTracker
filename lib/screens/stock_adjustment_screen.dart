import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/adjustment_type.dart';
import '../services/database_service.dart';

class StockAdjustmentScreen extends StatefulWidget {
  final Product product;
  const StockAdjustmentScreen({super.key, required this.product});

  @override
  State<StockAdjustmentScreen> createState() => _StockAdjustmentScreenState();
}

class _StockAdjustmentScreenState extends State<StockAdjustmentScreen> {
  final _quantityController = TextEditingController();
  AdjustmentType _selectedType = AdjustmentType.remove;
  final _db = DatabaseService();

  void _confirmAdjustment() async {
    int amount = int.tryParse(_quantityController.text) ?? 0;
    if (amount <= 0) return;

    // Negative for sales/removal, positive for adding stock
    int change = _selectedType == AdjustmentType.remove ? -amount : amount;
    
    // Update logic: ensures stock doesn't go below zero if removing
    int newQuantity = widget.product.quantity + change;
    if (newQuantity < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Insufficient stock!")),
      );
      return;
    }

    // Save to Firebase (Updating product and creating movement record)
    await _db.adjustStock(widget.product, change);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Adjust ${widget.product.name}")),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Current Stock: ${widget.product.quantity}", 
                   style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 24),
              
              // Material 3 Segmented Toggle
              SegmentedButton<AdjustmentType>(
                segments: const [
                  ButtonSegment(value: AdjustmentType.remove, label: Text("Sale"), icon: Icon(Icons.remove_circle_outline)),
                  ButtonSegment(value: AdjustmentType.add, label: Text("Restock"), icon: Icon(Icons.add_circle_outline)),
                ],
                selected: {_selectedType},
                onSelectionChanged: (Set<AdjustmentType> newSelection) {
                  setState(() => _selectedType = newSelection.first);
                },
              ),
              
              const SizedBox(height: 24),
              TextField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Quantity",
                  border: OutlineInputBorder(),
                  helperText: "Enter the amount to change",
                ),
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: _confirmAdjustment,
                icon: const Icon(Icons.check),
                label: const Text("Confirm Adjustment"),
                style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}