import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../services/stock_service.dart';
import '../models/user_model.dart';
import '../widgets/empty_state.dart';

class MasterPedidosScreen extends StatelessWidget {
  final AuthService _auth = AuthService();
  final StockService _stockService = StockService();

  MasterPedidosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pedidos Diarios'),
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: _auth.allUsers,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final personal = snapshot.data!
              .where((u) => u.role == 'vendedor' || u.role == 'vendedor_tienda')
              .toList();

          if (personal.isEmpty) {
            return const EmptyState(
              icon: Icons.person_off_outlined,
              title: 'Sin personal de ventas',
              message: 'No hay vendedores registrados para ver pedidos.',
            );
          }

          return StreamBuilder<QuerySnapshot>(
            stream: _stockService.getPedidosHoy(),
            builder: (context, pedidoSnapshot) {
              final Set<String> usuariosConPedido = {};
              if (pedidoSnapshot.hasData) {
                for (var doc in pedidoSnapshot.data!.docs) {
                  usuariosConPedido.add(doc['userId']);
                }
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                itemCount: personal.length,
                itemBuilder: (context, index) {
                  final v = personal[index];
                  final bool tienePedido = usuariosConPedido.contains(v.uid);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      onTap: tienePedido ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MasterPedidoDetalleScreen(user: v),
                          ),
                        );
                      } : null,
                      leading: CircleAvatar(
                        backgroundColor: tienePedido 
                            ? Colors.green.withValues(alpha: 0.1) 
                            : theme.colorScheme.primary.withValues(alpha: 0.1),
                        child: Icon(
                          v.role == 'vendedor' ? Icons.local_shipping_outlined : Icons.storefront_outlined,
                          color: tienePedido ? Colors.green : theme.colorScheme.primary,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        v.email.split('@')[0].toUpperCase(), 
                        style: const TextStyle(fontWeight: FontWeight.bold)
                      ),
                      subtitle: Text(
                        tienePedido ? 'PEDIDO RECIBIDO' : 'Sin pedido aún',
                        style: TextStyle(
                          color: tienePedido ? Colors.green : Colors.grey,
                          fontSize: 12
                        ),
                      ),
                      trailing: Icon(
                        tienePedido ? Icons.check_circle : Icons.pending_actions, 
                        color: tienePedido ? Colors.green : Colors.grey,
                        size: 18,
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

class MasterPedidoDetalleScreen extends StatelessWidget {
  final UserModel user;
  final StockService _stockService = StockService();

  MasterPedidoDetalleScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Pedido de: ${user.email.split('@')[0].toUpperCase()}'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _stockService.getPedidosDeUsuario(user.uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final items = snapshot.data!.docs;

          if (items.isEmpty) return const Center(child: Text("No hay detalles para este pedido."));

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final data = items[index].data() as Map<String, dynamic>;
              final String nota = data['nota'] ?? '';
              
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                      child: Icon(Icons.shopping_basket_outlined, color: theme.colorScheme.primary),
                    ),
                    title: Text(
                      data['productName'], 
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Cantidad solicitada', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        if (nota.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.note_outlined, size: 14, color: theme.colorScheme.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    nota,
                                    style: TextStyle(
                                      fontSize: 13, 
                                      color: theme.colorScheme.primary, 
                                      fontStyle: FontStyle.italic
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    trailing: Text(
                      '${data['quantity']} ${data['unit'].toString().toUpperCase()}',
                      style: TextStyle(
                        fontSize: 20, 
                        fontWeight: FontWeight.bold, 
                        color: theme.colorScheme.primary
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
