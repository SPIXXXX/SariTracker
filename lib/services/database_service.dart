// lib/services/database_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Add or update product
  Future<void> updateProduct(Product product) async {
    return _db.collection('products').doc(product.id).set(
      product.toMap(),
      SetOptions(merge: true),
    );
  }

  // Delete product
  Future<void> deleteProduct(String productId) async {
    return _db.collection('products').doc(productId).delete();
  }

  // Real-time stream for inventory status 
  Stream<List<Product>> getInventory() {
    return _db.collection('products').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Product(
          id: doc.id,
          name: doc['name'],
          category: doc['category'],
          quantity: doc['quantity'],
          costPrice: doc['costPrice'].toDouble(),
          sellingPrice: doc['sellingPrice'].toDouble(),
          lastUpdated: DateTime.parse(doc['lastUpdated']),
        )).toList());
  }
  Future<void> adjustStock(Product product, int change) async {
  final batch = _db.batch();
  final productRef = _db.collection('products').doc(product.id);
  final movementRef = _db.collection('movements').doc();

  // 1. Update Product Quantity
  batch.update(productRef, {
    'quantity': product.quantity + change,
    'lastUpdated': DateTime.now().toIso8601String(),
  });

  // 2. Log Movement for Profit Tracking
  batch.set(movementRef, {
    'productId': product.id,
    'quantityChange': change,
    'costPriceAtTime': product.costPrice,
    'sellingPriceAtTime': product.sellingPrice,
    'timestamp': FieldValue.serverTimestamp(),
  });

  await batch.commit();
}
}