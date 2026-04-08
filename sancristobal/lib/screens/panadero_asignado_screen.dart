import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/stock_service.dart';
import '../widgets/empty_state.dart';

class PanaderoAsignadoScreen extends StatelessWidget {
  final StockService _stockService = StockService();

  PanaderoAsignadoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pedidos del Master'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _stockService.getProduccionDiaria(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final items = snapshot.data!.docs;

          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.assignment_outlined,
              title: 'Sin asignaciones',
              message: 'El Master aún no ha enviado la lista de producción para hoy.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 10),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final data = items[index].data() as Map<String, dynamic>;
              int totalUnits = data['totalQuantity'] ?? 0;
              
              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance.collection('products').doc(data['productId']).get(),
                builder: (context, prodSnapshot) {
                  int piecesPerTray = 1;
                  String unit = 'PZS';
                  if (prodSnapshot.hasData && prodSnapshot.data!.exists) {
                    final pData = prodSnapshot.data!.data() as Map<String, dynamic>;
                    piecesPerTray = pData['piecesPerTray'] ?? 1;
                    unit = (pData['unit'] ?? 'PZS').toString().toUpperCase();
                  }

                  double trays = totalUnits / piecesPerTray;

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                        child: Icon(
                          Icons.bakery_dining_outlined, 
                          color: theme.colorScheme.primary,
                          size: 24,
                        ),
                      ),
                      title: Text(
                        data['productName'], 
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)
                      ),
                      subtitle: Text(
                        piecesPerTray > 1 
                          ? 'Capacidad: $piecesPerTray pzs/lata'
                          : 'Unidades directas',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$totalUnits $unit', 
                            style: TextStyle(
                              fontSize: 16, 
                              fontWeight: FontWeight.bold, 
                              color: theme.colorScheme.onSurface
                            )
                          ),
                          if (piecesPerTray > 1)
                            Text(
                              '${trays.toStringAsFixed(1)} LATAS', 
                              style: TextStyle(
                                color: theme.colorScheme.primary, 
                                fontWeight: FontWeight.bold, 
                                fontSize: 11
                              )
                            ),
                        ],
                      ),
                    ),
                  );
                }
              );
            },
          );
        },
      ),
    );
  }
}
