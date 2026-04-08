import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../services/stock_service.dart';
import '../models/user_model.dart';
import '../widgets/empty_state.dart';
import 'master_cuadre_detalle_screen.dart';

class MasterCuadresDiariosScreen extends StatelessWidget {
  final AuthService _auth = AuthService();
  final StockService _stockService = StockService();

  MasterCuadresDiariosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cuadres Diarios'),
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: _auth.allUsers,
        builder: (context, userSnapshot) {
          if (!userSnapshot.hasData) return const Center(child: CircularProgressIndicator());

          final vendedores = userSnapshot.data!
              .where((u) => u.role == 'vendedor' || u.role == 'vendedor_tienda')
              .toList();

          if (vendedores.isEmpty) {
            return const EmptyState(
              icon: Icons.people_outline,
              title: 'Sin vendedores',
              message: 'No hay personal de ventas registrado.',
            );
          }

          return StreamBuilder<QuerySnapshot>(
            stream: _stockService.getCuadresHoy(),
            builder: (context, cuadreSnapshot) {
              final Map<String, dynamic> cuadresRecibidos = {};
              if (cuadreSnapshot.hasData) {
                for (var doc in cuadreSnapshot.data!.docs) {
                  cuadresRecibidos[doc['userId']] = doc.data();
                }
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                itemCount: vendedores.length,
                itemBuilder: (context, index) {
                  final v = vendedores[index];
                  final cuadre = cuadresRecibidos[v.uid];
                  final bool completado = cuadre != null;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MasterCuadreDetalleScreen(
                              user: v,
                              cuadreData: cuadre,
                            ),
                          ),
                        );
                      },
                      leading: CircleAvatar(
                        backgroundColor: completado 
                            ? Colors.green.withValues(alpha: 0.1) 
                            : theme.colorScheme.primary.withValues(alpha: 0.1),
                        child: Icon(
                          completado ? Icons.check_circle_outline : Icons.pending_outlined,
                          color: completado ? Colors.green : theme.colorScheme.primary,
                        ),
                      ),
                      title: Text(
                        v.email.split('@')[0].toUpperCase(), 
                        style: const TextStyle(fontWeight: FontWeight.bold)
                      ),
                      subtitle: Text(
                        completado ? 'Cuadre Enviado' : 'Pendiente de envío',
                        style: TextStyle(
                          color: completado ? Colors.green : Colors.grey,
                          fontSize: 12
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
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
