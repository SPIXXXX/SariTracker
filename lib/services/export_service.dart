import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/product.dart';

class ExportService {
  static Future<void> exportInventoryToCSV(List<Product> products) async {
    // 1. Define CSV Headers
    List<List<dynamic>> rows = [
      ["Product Name", "Category", "Stock Quantity", "Cost Price", "Selling Price", "Last Updated"]
    ];

    // 2. Add Product Data
    for (var p in products) {
      rows.add([
        p.name,
        p.category,
        p.quantity,
        p.costPrice,
        p.sellingPrice,
        p.lastUpdated.toString(),
      ]);
    }

    // 3. Convert to CSV String
    String csvData = const ListToCsvConverter().convert(rows);

    // 4. Save to temporary directory
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/saritrack_inventory.csv');
    await file.writeAsString(csvData);

    // 5. Share/Export file
    await Share.shareXFiles([XFile(file.path)], text: 'SariTrack Inventory Export');
  }
}