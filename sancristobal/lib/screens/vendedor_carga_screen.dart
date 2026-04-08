import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/stock_service.dart';
import '../models/user_model.dart';
import 'vendedor_detalle_screen.dart';

class VendedorCargaScreen extends StatelessWidget {
  final StockService _stockService = StockService();

  VendedorCargaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserModel?>(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Carga de Hoy'),
      ),
      body: user == null 
        ? const Center(child: CircularProgressIndicator()) 
        : Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  border: Border(bottom: BorderSide(color: theme.dividerColor)),
                ),
                child: Text(
                  'Toca un producto para confirmar empaque:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    color: theme.colorScheme.onSurface
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _stockService.getVendedorStock(user.uid),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Text('Error al cargar datos: ${snapshot.error}', 
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red)),
                        ),
                      );
                    }

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final stockItems = snapshot.data?.docs ?? [];

                    if (stockItems.isEmpty) {
                      return const Center(
                        child: Text('Aún no tienes productos asignados.', 
                          style: TextStyle(color: Colors.grey))
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      itemCount: stockItems.length,
                      itemBuilder: (context, index) {
                        final doc = stockItems[index];
                        final data = doc.data() as Map<String, dynamic>;
                        final bool isPacked = data['status'] == 'empacado';

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          child: ListTile(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => VendedorDetalleScreen(
                                    docId: doc.id,
                                    data: data,
                                  ),
                                ),
                              );
                            },
                            leading: CircleAvatar(
                              backgroundColor: isPacked 
                                  ? Colors.green.withValues(alpha: 0.2) 
                                  : theme.colorScheme.primary.withValues(alpha: 0.1),
                              child: Text(
                                data['quantity'].toString(),
                                style: TextStyle(
                                  color: isPacked ? Colors.green : theme.colorScheme.primary, 
                                  fontWeight: FontWeight.bold
                                ),
                              ),
                            ),
                            title: Text(
                              data['productName'] ?? 'Producto sin nombre', 
                              style: const TextStyle(fontWeight: FontWeight.bold)
                            ),
                            trailing: Icon(
                              isPacked ? Icons.check_circle : Icons.radio_button_unchecked,
                              color: isPacked ? Colors.green : Colors.grey,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
    );
  }
}
