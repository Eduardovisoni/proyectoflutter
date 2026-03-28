import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<ProductModel>> get products {
    return _db.collection('products').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ProductModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<void> addProduct(String name, double price, String unit, int pieces, String category) async {
    await _db.collection('products').add({
      'name': name,
      'price': price,
      'unit': unit,
      'piecesPerTray': pieces,
      'category': category,
    });
  }

  Future<void> updateProduct(String id, String name, double price, String unit, int pieces, String category) async {
    await _db.collection('products').doc(id).update({
      'name': name,
      'price': price,
      'unit': unit,
      'piecesPerTray': pieces,
      'category': category,
    });
  }

  Future<void> deleteProduct(String id) async {
    await _db.collection('products').doc(id).delete();
  }
}
