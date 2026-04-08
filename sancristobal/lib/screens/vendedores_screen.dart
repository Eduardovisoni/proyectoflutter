import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'vendedor_carga_screen.dart';
import 'vendedor_pedido_screen.dart';
import 'vendedor_cuadre_screen.dart';

class VendedoresScreen extends StatelessWidget {
  VendedoresScreen({super.key});

  final AuthService _auth = AuthService();

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que quieres salir?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _auth.signOut();
            },
            child: const Text('SALIR', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('San Cristóbal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: () => _confirmSignOut(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hola, Vendedor',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
            ),
            const SizedBox(height: 30),
            
            _buildActionCard(
              context,
              title: 'Carga de Hoy',
              subtitle: 'Revisa y confirma tus productos',
              icon: Icons.local_shipping_outlined,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => VendedorCargaScreen())),
            ),
            
            _buildActionCard(
              context,
              title: 'Hacer Pedido',
              subtitle: 'Solicita pan para el siguiente turno',
              icon: Icons.add_shopping_cart_outlined,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => VendedorPedidoScreen())),
            ),

            _buildActionCard(
              context,
              title: 'Cuadre de Caja',
              subtitle: 'Registra tus ventas y gastos',
              icon: Icons.calculate_outlined,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => VendedorCuadreScreen())),
            ),

            const SizedBox(height: 40),
            const Center(
              child: Opacity(
                opacity: 0.5,
                child: Column(
                  children: [
                    Icon(Icons.bakery_dining, size: 40, color: Colors.grey),
                    SizedBox(height: 10),
                    Text('App San Cristóbal v1.0', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, {
    required String title, 
    required String subtitle, 
    required IconData icon, 
    required VoidCallback onTap
  }) {
    final theme = Theme.of(context);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.grey.shade900),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black, // Fondo negro para el icono en modo oscuro
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: theme.colorScheme.primary, size: 28),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
