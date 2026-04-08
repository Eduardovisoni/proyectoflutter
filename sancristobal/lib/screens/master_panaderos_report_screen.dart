import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../services/product_service.dart';
import '../services/stock_service.dart';
import '../models/product_model.dart';
import '../widgets/empty_state.dart';

class MasterPanaderosReportScreen extends StatelessWidget {
  final StockService _stockService = StockService();
  final ProductService _productService = ProductService();

  MasterPanaderosReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Total Producción Panaderos'),
      ),
      body: StreamBuilder<List<ProductModel>>(
        stream: _productService.products,
        builder: (context, prodSnapshot) {
          if (!prodSnapshot.hasData) return const Center(child: CircularProgressIndicator());
          final products = prodSnapshot.data!;

          if (products.isEmpty) {
            return const EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'Catálogo vacío',
              message: 'Crea productos primero para ver los reportes.',
            );
          }

          return StreamBuilder<QuerySnapshot>(
            stream: _stockService.getProduccionReportadaHoy(),
            builder: (context, reportSnapshot) {
              final reports = reportSnapshot.data?.docs ?? [];
              
              Map<String, dynamic> reportMap = {};
              for (var doc in reports) {
                reportMap[doc['productId']] = doc.data();
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 10),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  final report = reportMap[product.id];
                  
                  final int quantity = report?['quantity'] ?? 0;
                  final String panadero = report?['panaderoEmail'] ?? 'Sin reporte';
                  final Timestamp? updateTime = report?['lastUpdate'];
                  
                  String timeStr = '--:--';
                  if (updateTime != null) {
                    timeStr = DateFormat('HH:mm').format(updateTime.toDate());
                  }

                  final bool reported = quantity > 0;

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: reported 
                            ? theme.colorScheme.primary.withValues(alpha: 0.1) 
                            : Colors.grey.shade900,
                        child: Icon(
                          product.unit == 'latas' ? Icons.grid_on_outlined : Icons.bakery_dining_outlined,
                          color: reported ? theme.colorScheme.primary : Colors.grey,
                          size: 20,
                        ),
                      ),
                      title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Responsable: $panadero', style: const TextStyle(fontSize: 12)),
                          Text('Última act: $timeStr', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: reported ? theme.colorScheme.primary : Colors.grey.shade900,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$quantity',
                          style: TextStyle(
                            color: reported ? Colors.white : Colors.grey, 
                            fontWeight: FontWeight.bold, 
                            fontSize: 16
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
