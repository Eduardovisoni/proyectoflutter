import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'panadero_reporte_screen.dart';
import 'panadero_asignado_screen.dart';

class PanaderosScreen extends StatelessWidget {
  final AuthService _auth = AuthService();

  PanaderosScreen({super.key});

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que quieres salir?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              _auth.signOut();
            },
            child: const Text('CERRAR SESIÓN', style: TextStyle(color: Colors.white)),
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
        centerTitle: true,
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
              'Hola, Panadero',
              style: TextStyle(
                fontSize: 26, 
                fontWeight: FontWeight.bold, 
                color: theme.colorScheme.onSurface
              ),
            ),
            const SizedBox(height: 30),
            
            _buildSectionHeader('Operaciones'),
            const SizedBox(height: 15),
            _buildMenuCard(
              context,
              title: 'Pedidos del Master',
              subtitle: 'Ver lo que se debe producir hoy',
              icon: Icons.assignment_turned_in_outlined,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PanaderoAsignadoScreen())),
            ),
            _buildMenuCard(
              context,
              title: 'Reportar Producción',
              subtitle: 'Registrar el pan horneado',
              icon: Icons.add_chart_outlined,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PanaderoReporteScreen())),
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

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
    );
  }

  Widget _buildMenuCard(BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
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
                  color: Colors.black,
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
