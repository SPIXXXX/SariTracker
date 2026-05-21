import 'package:flutter/material.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import '../services/export_service.dart';

class InventoryScreen extends StatefulWidget {
  final List<Product> allProducts;
  const InventoryScreen({super.key, required this.allProducts});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    // Filter logic: optimized to calculate search query once
    final totalProducts = widget.allProducts.length;
    final totalStock = widget.allProducts.fold(0, (sum, p) => sum + p.quantity);
    final searchLower = _searchQuery.trim().toLowerCase();
    final filteredProducts = searchLower.isEmpty
        ? widget.allProducts
        : widget.allProducts.where((product) {
            return product.name.toLowerCase().contains(searchLower) ||
                product.category.toLowerCase().contains(searchLower);
          }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("SariTrack Inventory"),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: "Export CSV",
            onPressed: widget.allProducts.isEmpty
                ? null
                : () async {
                    try {
                      await ExportService.exportInventoryToCSV(
                        widget.allProducts,
                      );
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Inventory exported successfully!"),
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Export failed: $e")),
                        );
                      }
                    }
                  },
          ),
        ],
      ),
      body: Column(
        children: [
          // --- Statistics Header ---
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF8A50), Color(0xFFFFD180)],
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  _buildMiniStatCard(
                    "Total Items",
                    totalProducts.toString(),
                    Icons.inventory_2_outlined,
                  ),
                  _buildMiniStatCard(
                    "Stock Qty",
                    totalStock.toString(),
                    Icons.analytics,
                  ),
                  _buildMiniStatCard(
                    "Low Stock",
                    widget.allProducts
                        .where((p) => p.quantity < 5)
                        .length
                        .toString(),
                    Icons.warning_amber_rounded,
                  ),
                  _buildMiniStatCard(
                    "Critical",
                    widget.allProducts
                        .where((p) => p.quantity == 0)
                        .length
                        .toString(),
                    Icons.error_outline,
                  ),
                ],
              ),
            ),
          ),

          // --- Material 3 Search Bar ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: SearchBar(
              hintText: "Search products or categories...",
              leading: const Icon(Icons.search),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              elevation: WidgetStateProperty.all(0.0),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              backgroundColor: WidgetStateProperty.all(Colors.grey[100]),
            ),
          ),

          // --- Results Grid ---
          Expanded(
            child: filteredProducts.isEmpty
                ? const Center(child: Text("No products found."))
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.85,
                        ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) => ProductCard(
                      key: ValueKey(filteredProducts[index].id),
                      product: filteredProducts[index],
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Logic to show Add Product dialog or screen
        },
        icon: const Icon(Icons.add),
        label: const Text("New Product"),
      ),
    );
  }

  Widget _buildMiniStatCard(String label, String value, IconData icon) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 10)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
