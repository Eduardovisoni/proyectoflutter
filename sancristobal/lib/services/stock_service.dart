import 'package:cloud_firestore/cloud_firestore.dart';

class StockService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Master asigna stock a vendedores
  Future<void> assignStockToVendedores({
    required String productId,
    required String productName,
    required double price, 
    required Map<String, int> assignments, 
    required int totalSumToAssign, 
    required String unit,
  }) async {
    final String today = DateTime.now().toString().split(' ')[0];
    final DocumentReference reportRef = _db.collection('produccion_reportada').doc('${productId}_$today');

    return _db.runTransaction((transaction) async {
      DocumentSnapshot reportSnap = await transaction.get(reportRef);
      
      if (!reportSnap.exists) {
        throw Exception("No hay producción reportada para este producto hoy.");
      }

      int currentAvailable = reportSnap['quantity'] ?? 0;

      if (currentAvailable < totalSumToAssign) {
        throw Exception("Stock insuficiente. Disponible: $currentAvailable");
      }

      transaction.update(reportRef, {
        'quantity': currentAvailable - totalSumToAssign,
        'lastUpdate': FieldValue.serverTimestamp(),
      });

      assignments.forEach((userId, quantity) {
        if (quantity > 0) {
          DocumentReference stockRef = _db.collection('vendedor_stock').doc('${userId}_${productId}_$today');
          transaction.set(stockRef, {
            'userId': userId,
            'productId': productId,
            'productName': productName,
            'price': price, 
            'quantity': FieldValue.increment(quantity),
            'unit': unit,
            'date': today,
            'status': 'pendiente',
            'timestamp': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
      });
    });
  }

  // Guardar gastos y finalizar cuadre del día
  Future<void> enviarCuadreFinal({
    required String userId,
    required String userEmail,
    required List<Map<String, dynamic>> gastos,
    required double totalVentas,
    required double totalGastos,
    required double efectivoEntregar,
  }) async {
    final String today = DateTime.now().toString().split(' ')[0];
    
    await _db.collection('cuadres_finales').doc('${userId}_$today').set({
      'userId': userId,
      'userEmail': userEmail,
      'date': today,
      'gastos': gastos,
      'totalVentas': totalVentas,
      'totalGastos': totalGastos,
      'efectivoEntregar': efectivoEntregar,
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'completado',
    });
  }

  // Registro de Cuadre de producto individual
  Future<void> registrarCuadre({
    required String docId,
    required int sold,
    required int returned,
  }) async {
    await _db.collection('vendedor_stock').doc(docId).update({
      'soldQuantity': sold,
      'returnedQuantity': returned,
      'status': 'cuadrado',
      'cuadreTimestamp': FieldValue.serverTimestamp(),
    });
  }

  // Vendedor confirma empaque (MÉTODO RESTAURADO)
  Future<void> confirmarEmpaque(String docId, bool completado, String nota) async {
    await _db.collection('vendedor_stock').doc(docId).update({
      'status': completado ? 'empacado' : 'pendiente',
      'nota': nota,
      'timestamp_packed': FieldValue.serverTimestamp(),
    });
  }

  // Vendedor/Tienda registra pedido manual
  Future<void> registrarPedido({
    required String productId,
    required String productName,
    required int quantity,
    required String unit,
    required String userEmail,
    required String userId,
    String nota = '',
  }) async {
    final String today = DateTime.now().toString().split(' ')[0];
    await _db.collection('pedidos').add({
      'userId': userId,
      'userEmail': userEmail,
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'unit': unit,
      'nota': nota,
      'date': today,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Panadero reporta producción
  Future<void> reportarProduccionManual({
    required String productId,
    required String productName,
    required int quantity,
    required String unit,
    required String panaderoEmail,
  }) async {
    final String today = DateTime.now().toString().split(' ')[0];
    await _db.collection('produccion_reportada').doc('${productId}_$today').set({
      'productId': productId,
      'productName': productName,
      'quantity': FieldValue.increment(quantity),
      'unit': unit,
      'panaderoEmail': panaderoEmail,
      'date': today,
      'lastUpdate': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Master envía pedido a producción
  Future<void> enviarPedidoAProduccion(String productId, String productName, int totalQuantity) async {
    final String today = DateTime.now().toString().split(' ')[0];
    await _db.collection('produccion_diaria').doc('${productId}_$today').set({
      'productId': productId,
      'productName': productName,
      'totalQuantity': totalQuantity,
      'date': today,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Streams
  Stream<QuerySnapshot> getCuadresHoy() {
    final String today = DateTime.now().toString().split(' ')[0];
    return _db.collection('cuadres_finales').where('date', isEqualTo: today).snapshots();
  }

  Stream<DocumentSnapshot> getCuadreFinalUsuario(String userId) {
    final String today = DateTime.now().toString().split(' ')[0];
    return _db.collection('cuadres_finales').doc('${userId}_$today').snapshots();
  }

  Stream<QuerySnapshot> getProduccionDiaria() {
    final String today = DateTime.now().toString().split(' ')[0];
    return _db.collection('produccion_diaria').where('date', isEqualTo: today).snapshots();
  }

  Stream<QuerySnapshot> getVendedorStock(String userId) {
    final String today = DateTime.now().toString().split(' ')[0];
    return _db.collection('vendedor_stock')
        .where('userId', isEqualTo: userId)
        .where('date', isEqualTo: today)
        .snapshots();
  }

  Stream<QuerySnapshot> getProduccionReportadaHoy() {
    final String today = DateTime.now().toString().split(' ')[0];
    return _db.collection('produccion_reportada').where('date', isEqualTo: today).snapshots();
  }

  Stream<DocumentSnapshot> getProduccionReportadaDeProducto(String productId) {
    final String today = DateTime.now().toString().split(' ')[0];
    return _db.collection('produccion_reportada').doc('${productId}_$today').snapshots();
  }

  Stream<QuerySnapshot> getPedidosHoy() {
    final String today = DateTime.now().toString().split(' ')[0];
    return _db.collection('pedidos').where('date', isEqualTo: today).snapshots();
  }

  Stream<QuerySnapshot> getPedidosDeUsuario(String userId) {
    final String today = DateTime.now().toString().split(' ')[0];
    return _db.collection('pedidos')
        .where('userId', isEqualTo: userId)
        .where('date', isEqualTo: today)
        .snapshots();
  }
}
