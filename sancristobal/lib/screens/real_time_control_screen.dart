import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../widgets/empty_state.dart';

class RealTimeControlScreen extends StatelessWidget {
  final AuthService _auth = AuthService();

  RealTimeControlScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitor en Tiempo Real'),
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: _auth.allUsers,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final vendedores = snapshot.data!
              .where((u) => u.role == 'vendedor' || u.role == 'vendedor_tienda')
              .toList();

          if (vendedores.isEmpty) {
            return const EmptyState(
              icon: Icons.monitor_heart_outlined,
              title: 'Sin personal de ventas',
              message: 'No hay vendedores registrados para monitorear. Crea personal en Gestión de Usuarios.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 10),
            itemCount: vendedores.length,
            itemBuilder: (context, index) {
              final v = vendedores[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                    child: Icon(
                      v.role == 'vendedor' ? Icons.local_shipping_outlined : Icons.storefront_outlined,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    v.email.split('@')[0].toUpperCase(), 
                    style: const TextStyle(fontWeight: FontWeight.bold)
                  ),
                  subtitle: const Text('Toca para ver su progreso de carga', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => VendedorStatusDetail(user: v),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class VendedorStatusDetail extends StatelessWidget {
  final UserModel user;

  const VendedorStatusDetail({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final String today = DateTime.now().toString().split(' ')[0];
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Carga de: ${user.email.split('@')[0].toUpperCase()}'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('vendedor_stock')
            .where('userId', isEqualTo: user.uid)
            .where('date', isEqualTo: today)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final items = snapshot.data!.docs;

          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.hourglass_empty,
              title: 'Sin carga asignada',
              message: 'Este vendedor aún no tiene productos asignados para el día de hoy.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final data = items[index].data() as Map<String, dynamic>;
              final bool isPacked = data['status'] == 'empacado';
              final String nota = data['nota'] ?? '';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isPacked 
                        ? Colors.green.withValues(alpha: 0.1) 
                        : theme.colorScheme.primary.withValues(alpha: 0.1),
                    child: Icon(
                      isPacked ? Icons.check_circle_outline : Icons.pending_outlined,
                      color: isPacked ? Colors.green : theme.colorScheme.primary,
                    ),
                  ),
                  title: Text(
                    data['productName'], 
                    style: const TextStyle(fontWeight: FontWeight.bold)
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cantidad: ${data['quantity']} ${data['unit'] ?? ""}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      if (nota.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded, size: 14, color: Colors.redAccent),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'NOTA: $nota',
                                  style: const TextStyle(
                                    fontSize: 11, 
                                    color: Colors.redAccent, 
                                    fontWeight: FontWeight.bold
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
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
